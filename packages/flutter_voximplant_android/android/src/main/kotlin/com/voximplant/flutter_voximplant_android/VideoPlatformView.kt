package com.voximplant.flutter_voximplant_android

import android.content.Context
import android.graphics.Color
import android.util.Log
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import com.voximplant.android.sdk.calls.RenderScaleType
import com.voximplant.android.sdk.calls.VICalls
import com.voximplant.android.sdk.calls.VideoStream
import com.voximplant.webrtc.RendererCommon
import com.voximplant.webrtc.TextureViewRenderer
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

internal const val VIDEO_VIEW_TYPE = "com.voximplant.flutter_voximplant/video_view"

private const val TAG = "VoximplantVideoView"

internal class VideoViewFactory(
  private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
  override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
    return VoximplantVideoPlatformView(
      context = context,
      viewId = viewId,
      messenger = messenger,
    )
  }
}

internal class VoximplantVideoPlatformView(
  context: Context,
  viewId: Int,
  private val messenger: BinaryMessenger,
) : PlatformView, VideoViewHostApi {
  private val renderer = TextureViewRenderer(context)
  private val container = FrameLayout(context)
  private val channelSuffix = viewId.toString()
  private var streamId = ""
  private var scale = RenderScaleType.Fit
  private var startupFailureMessage: String? = null
  private var rendererReady = false
  private var frameWidth = 0
  private var frameHeight = 0

  private val rendererEvents = object : RendererCommon.RendererEvents {
    override fun onFirstFrameRendered() = Unit

    override fun onFrameResolutionChanged(width: Int, height: Int, rotation: Int) = Unit
  }

  private val onDisplaySize: (Int, Int, Int) -> Unit = { width, height, rotation ->
    val swap = rotation == 90 || rotation == 270
    val displayWidth = if (swap) height else width
    val displayHeight = if (swap) width else height
    if (displayWidth > 0 && displayHeight > 0) {
      frameWidth = displayWidth
      frameHeight = displayHeight
      layoutRenderer()
    }
  }

  private val rendererCallback = object : VideoStream.RendererCallback {
    override fun onStarted() = Unit

    override fun onError(error: VideoStream.Error) {}
  }

  init {
    VideoViewHostApi.setUp(messenger, this, channelSuffix)
    container.setBackgroundColor(Color.BLACK)
    container.clipChildren = true
    container.addView(
      renderer,
      FrameLayout.LayoutParams(0, 0, Gravity.CENTER),
    )
    container.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ ->
      layoutRenderer()
    }
    val eglBase = VICalls.eglBase
    if (eglBase == null) {
      startupFailureMessage = "EGL is not initialized"
    } else {
      renderer.init(eglBase.eglBaseContext, rendererEvents)
      applyRendererScaling()
      rendererReady = true
    }
  }

  override fun getView(): View = container

  override fun setStream(streamId: String) {
    startupFailureMessage?.let { message ->
      startupFailureMessage = null
      return
    }
    if (!rendererReady) {
      return
    }
    rebind(streamId)
  }

  override fun setScaleType(scale: VideoScaleTypeDto) {
    val next = renderScale(scale)
    if (this.scale == next) {
      return
    }
    this.scale = next
    applyRendererScaling()
    layoutRenderer()
  }

  override fun dispose() {
    detach()
    renderer.release()
    VideoViewHostApi.setUp(messenger, null, channelSuffix)
  }

  private fun bind(id: String) {
    streamId = id
    if (id.isEmpty()) {
      return
    }
    val stream = LocalVideoStreamStore.get(id) ?: return 
    LocalVideoStreamStore.addSizeListener(stream, onDisplaySize)
    stream.addVideoRenderer(renderer, scale, rendererCallback)
  }

  private fun rebind(id: String) {
    detach()
    bind(id)
  }

  private fun detach() {
    LocalVideoStreamStore.removeSizeListener(streamId, onDisplaySize)
    LocalVideoStreamStore.get(streamId)?.removeVideoRenderer(renderer)
  }

  private fun layoutRenderer() {
    val parentWidth = container.width
    val parentHeight = container.height
    if (parentWidth <= 0 || parentHeight <= 0 || frameWidth <= 0 || frameHeight <= 0) {
      return
    }
    val fitted = childSize(
      parentWidth = parentWidth,
      parentHeight = parentHeight,
      frameWidth = frameWidth,
      frameHeight = frameHeight,
      fill = scale == RenderScaleType.Fill,
    )
    val params = renderer.layoutParams as FrameLayout.LayoutParams
    if (params.width == fitted.first && params.height == fitted.second) {
      return
    }
    params.width = fitted.first
    params.height = fitted.second
    params.gravity = Gravity.CENTER
    renderer.layoutParams = params
  }

  private fun applyRendererScaling() {
    val scaling = when (scale) {
      RenderScaleType.Fill -> RendererCommon.ScalingType.SCALE_ASPECT_FILL
      else -> RendererCommon.ScalingType.SCALE_ASPECT_FIT
    }
    renderer.setScalingType(scaling)
  }
}

private fun childSize(
  parentWidth: Int,
  parentHeight: Int,
  frameWidth: Int,
  frameHeight: Int,
  fill: Boolean,
): Pair<Int, Int> {
  val frameAspect = frameWidth.toFloat() / frameHeight.toFloat()
  val parentAspect = parentWidth.toFloat() / parentHeight.toFloat()
  val matchWidth = if (fill) frameAspect < parentAspect else frameAspect > parentAspect
  return if (matchWidth) {
    val height = (parentWidth / frameAspect).toInt().coerceAtLeast(1)
    parentWidth to height
  } else {
    val width = (parentHeight * frameAspect).toInt().coerceAtLeast(1)
    width to parentHeight
  }
}

private fun renderScale(scale: VideoScaleTypeDto): RenderScaleType {
  return if (scale == VideoScaleTypeDto.FILL) RenderScaleType.Fill else RenderScaleType.Fit
}
