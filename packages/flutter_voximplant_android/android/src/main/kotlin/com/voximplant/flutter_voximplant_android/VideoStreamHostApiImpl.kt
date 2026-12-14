package com.voximplant.flutter_voximplant_android

internal class VideoStreamHostApiImpl : VideoStreamHostApi {
  override fun createLocalVideoStream(): String = LocalVideoStreamStore.create()

  override fun releaseLocalVideoStream(id: String) {
    LocalVideoStreamStore.release(id)
  }
}
