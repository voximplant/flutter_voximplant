package com.voximplant.flutter_voximplant_android

import android.util.Log
import com.voximplant.android.sdk.calls.LocalVideoStream
import com.voximplant.android.sdk.calls.Rotation
import com.voximplant.android.sdk.calls.VideoStream
import com.voximplant.android.sdk.calls.video.CameraVideoSource

internal object LocalVideoStreamStore {
  private const val TAG = "LocalVideoStreamStore"
  private val streams = LinkedHashMap<String, LocalVideoStream>()
  private val sizeListeners = HashMap<String, MutableSet<(Int, Int, Int) -> Unit>>()

  fun create(): String {
    val stream = LocalVideoStream(CameraVideoSource)
    streams[stream.id] = stream
    return stream.id
  }

  fun get(id: String): LocalVideoStream? = streams[id]

  fun releaseAll() {
    streams.keys.toList().forEach(::release)
  }

  fun release(id: String) {
    sizeListeners.remove(id)
    val stream = streams.remove(id) ?: return
    stream.onSizeChangedCallback = null
    try {
      stream.removeAllVideoRenderers()
    } catch (error: RuntimeException) {
      Log.e(TAG, "Failed to release local video stream $id", error)
    }
  }

  fun addSizeListener(stream: VideoStream, listener: (Int, Int, Int) -> Unit) {
    val id = stream.id
    sizeListeners.getOrPut(id) { linkedSetOf() }.add(listener)
    stream.onSizeChangedCallback = object : VideoStream.OnSizeChangedCallback {
      override fun onSizeChanged(width: Int, height: Int, rotation: Rotation) {
        sizeListeners[id]?.toList()?.forEach { it(width, height, rotation.degrees) }
      }
    }
  }

  fun removeSizeListener(id: String, listener: (Int, Int, Int) -> Unit) {
    streams[id]?.onSizeChangedCallback = null
    sizeListeners[id]?.remove(listener)
  }
}
