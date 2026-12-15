.section .data
.global _g_winmm_procs
_g_winmm_procs:
    .space 768

.section .text
.global _proxy_mciExecute
_proxy_mciExecute:
    jmp *(_g_winmm_procs + 0)
.global _proxy_CloseDriver
_proxy_CloseDriver:
    jmp *(_g_winmm_procs + 4)
.global _proxy_DefDriverProc
_proxy_DefDriverProc:
    jmp *(_g_winmm_procs + 8)
.global _proxy_DriverCallback
_proxy_DriverCallback:
    jmp *(_g_winmm_procs + 12)
.global _proxy_DrvGetModuleHandle
_proxy_DrvGetModuleHandle:
    jmp *(_g_winmm_procs + 16)
.global _proxy_GetDriverModuleHandle
_proxy_GetDriverModuleHandle:
    jmp *(_g_winmm_procs + 20)
.global _proxy_NotifyCallbackData
_proxy_NotifyCallbackData:
    jmp *(_g_winmm_procs + 24)
.global _proxy_OpenDriver
_proxy_OpenDriver:
    jmp *(_g_winmm_procs + 28)
.global _proxy_PlaySound
_proxy_PlaySound:
    jmp *(_g_winmm_procs + 32)
.global _proxy_PlaySoundA
_proxy_PlaySoundA:
    jmp *(_g_winmm_procs + 36)
.global _proxy_PlaySoundW
_proxy_PlaySoundW:
    jmp *(_g_winmm_procs + 40)
.global _proxy_SendDriverMessage
_proxy_SendDriverMessage:
    jmp *(_g_winmm_procs + 44)
.global _proxy_WOW32DriverCallback
_proxy_WOW32DriverCallback:
    jmp *(_g_winmm_procs + 48)
.global _proxy_WOW32ResolveMultiMediaHandle
_proxy_WOW32ResolveMultiMediaHandle:
    jmp *(_g_winmm_procs + 52)
.global _proxy_WOWAppExit
_proxy_WOWAppExit:
    jmp *(_g_winmm_procs + 56)
.global _proxy_aux32Message
_proxy_aux32Message:
    jmp *(_g_winmm_procs + 60)
.global _proxy_auxGetDevCapsA
_proxy_auxGetDevCapsA:
    jmp *(_g_winmm_procs + 64)
.global _proxy_auxGetDevCapsW
_proxy_auxGetDevCapsW:
    jmp *(_g_winmm_procs + 68)
.global _proxy_auxGetNumDevs
_proxy_auxGetNumDevs:
    jmp *(_g_winmm_procs + 72)
.global _proxy_auxGetVolume
_proxy_auxGetVolume:
    jmp *(_g_winmm_procs + 76)
.global _proxy_auxOutMessage
_proxy_auxOutMessage:
    jmp *(_g_winmm_procs + 80)
.global _proxy_auxSetVolume
_proxy_auxSetVolume:
    jmp *(_g_winmm_procs + 84)
.global _proxy_joy32Message
_proxy_joy32Message:
    jmp *(_g_winmm_procs + 88)
.global _proxy_joyConfigChanged
_proxy_joyConfigChanged:
    jmp *(_g_winmm_procs + 92)
.global _proxy_joyGetDevCapsA
_proxy_joyGetDevCapsA:
    jmp *(_g_winmm_procs + 96)
.global _proxy_joyGetDevCapsW
_proxy_joyGetDevCapsW:
    jmp *(_g_winmm_procs + 100)
.global _proxy_joyGetNumDevs
_proxy_joyGetNumDevs:
    jmp *(_g_winmm_procs + 104)
.global _proxy_joyGetPos
_proxy_joyGetPos:
    jmp *(_g_winmm_procs + 108)
.global _proxy_joyGetPosEx
_proxy_joyGetPosEx:
    jmp *(_g_winmm_procs + 112)
.global _proxy_joyGetThreshold
_proxy_joyGetThreshold:
    jmp *(_g_winmm_procs + 116)
.global _proxy_joyReleaseCapture
_proxy_joyReleaseCapture:
    jmp *(_g_winmm_procs + 120)
.global _proxy_joySetCapture
_proxy_joySetCapture:
    jmp *(_g_winmm_procs + 124)
.global _proxy_joySetThreshold
_proxy_joySetThreshold:
    jmp *(_g_winmm_procs + 128)
.global _proxy_mci32Message
_proxy_mci32Message:
    jmp *(_g_winmm_procs + 132)
.global _proxy_mciDriverNotify
_proxy_mciDriverNotify:
    jmp *(_g_winmm_procs + 136)
.global _proxy_mciDriverYield
_proxy_mciDriverYield:
    jmp *(_g_winmm_procs + 140)
.global _proxy_mciFreeCommandResource
_proxy_mciFreeCommandResource:
    jmp *(_g_winmm_procs + 144)
.global _proxy_mciGetCreatorTask
_proxy_mciGetCreatorTask:
    jmp *(_g_winmm_procs + 148)
.global _proxy_mciGetDeviceIDA
_proxy_mciGetDeviceIDA:
    jmp *(_g_winmm_procs + 152)
.global _proxy_mciGetDeviceIDFromElementIDA
_proxy_mciGetDeviceIDFromElementIDA:
    jmp *(_g_winmm_procs + 156)
.global _proxy_mciGetDeviceIDFromElementIDW
_proxy_mciGetDeviceIDFromElementIDW:
    jmp *(_g_winmm_procs + 160)
.global _proxy_mciGetDeviceIDW
_proxy_mciGetDeviceIDW:
    jmp *(_g_winmm_procs + 164)
.global _proxy_mciGetDriverData
_proxy_mciGetDriverData:
    jmp *(_g_winmm_procs + 168)
.global _proxy_mciGetErrorStringA
_proxy_mciGetErrorStringA:
    jmp *(_g_winmm_procs + 172)
.global _proxy_mciGetErrorStringW
_proxy_mciGetErrorStringW:
    jmp *(_g_winmm_procs + 176)
.global _proxy_mciGetYieldProc
_proxy_mciGetYieldProc:
    jmp *(_g_winmm_procs + 180)
.global _proxy_mciLoadCommandResource
_proxy_mciLoadCommandResource:
    jmp *(_g_winmm_procs + 184)
.global _proxy_mciSendCommandA
_proxy_mciSendCommandA:
    jmp *(_g_winmm_procs + 188)
.global _proxy_mciSendCommandW
_proxy_mciSendCommandW:
    jmp *(_g_winmm_procs + 192)
.global _proxy_mciSendStringA
_proxy_mciSendStringA:
    jmp *(_g_winmm_procs + 196)
.global _proxy_mciSendStringW
_proxy_mciSendStringW:
    jmp *(_g_winmm_procs + 200)
.global _proxy_mciSetDriverData
_proxy_mciSetDriverData:
    jmp *(_g_winmm_procs + 204)
.global _proxy_mciSetYieldProc
_proxy_mciSetYieldProc:
    jmp *(_g_winmm_procs + 208)
.global _proxy_mid32Message
_proxy_mid32Message:
    jmp *(_g_winmm_procs + 212)
.global _proxy_midiConnect
_proxy_midiConnect:
    jmp *(_g_winmm_procs + 216)
.global _proxy_midiDisconnect
_proxy_midiDisconnect:
    jmp *(_g_winmm_procs + 220)
.global _proxy_midiInAddBuffer
_proxy_midiInAddBuffer:
    jmp *(_g_winmm_procs + 224)
.global _proxy_midiInClose
_proxy_midiInClose:
    jmp *(_g_winmm_procs + 228)
.global _proxy_midiInGetDevCapsA
_proxy_midiInGetDevCapsA:
    jmp *(_g_winmm_procs + 232)
.global _proxy_midiInGetDevCapsW
_proxy_midiInGetDevCapsW:
    jmp *(_g_winmm_procs + 236)
.global _proxy_midiInGetErrorTextA
_proxy_midiInGetErrorTextA:
    jmp *(_g_winmm_procs + 240)
.global _proxy_midiInGetErrorTextW
_proxy_midiInGetErrorTextW:
    jmp *(_g_winmm_procs + 244)
.global _proxy_midiInGetID
_proxy_midiInGetID:
    jmp *(_g_winmm_procs + 248)
.global _proxy_midiInGetNumDevs
_proxy_midiInGetNumDevs:
    jmp *(_g_winmm_procs + 252)
.global _proxy_midiInMessage
_proxy_midiInMessage:
    jmp *(_g_winmm_procs + 256)
.global _proxy_midiInOpen
_proxy_midiInOpen:
    jmp *(_g_winmm_procs + 260)
.global _proxy_midiInPrepareHeader
_proxy_midiInPrepareHeader:
    jmp *(_g_winmm_procs + 264)
.global _proxy_midiInReset
_proxy_midiInReset:
    jmp *(_g_winmm_procs + 268)
.global _proxy_midiInStart
_proxy_midiInStart:
    jmp *(_g_winmm_procs + 272)
.global _proxy_midiInStop
_proxy_midiInStop:
    jmp *(_g_winmm_procs + 276)
.global _proxy_midiInUnprepareHeader
_proxy_midiInUnprepareHeader:
    jmp *(_g_winmm_procs + 280)
.global _proxy_midiOutCacheDrumPatches
_proxy_midiOutCacheDrumPatches:
    jmp *(_g_winmm_procs + 284)
.global _proxy_midiOutCachePatches
_proxy_midiOutCachePatches:
    jmp *(_g_winmm_procs + 288)
.global _proxy_midiOutClose
_proxy_midiOutClose:
    jmp *(_g_winmm_procs + 292)
.global _proxy_midiOutGetDevCapsA
_proxy_midiOutGetDevCapsA:
    jmp *(_g_winmm_procs + 296)
.global _proxy_midiOutGetDevCapsW
_proxy_midiOutGetDevCapsW:
    jmp *(_g_winmm_procs + 300)
.global _proxy_midiOutGetErrorTextA
_proxy_midiOutGetErrorTextA:
    jmp *(_g_winmm_procs + 304)
.global _proxy_midiOutGetErrorTextW
_proxy_midiOutGetErrorTextW:
    jmp *(_g_winmm_procs + 308)
.global _proxy_midiOutGetID
_proxy_midiOutGetID:
    jmp *(_g_winmm_procs + 312)
.global _proxy_midiOutGetNumDevs
_proxy_midiOutGetNumDevs:
    jmp *(_g_winmm_procs + 316)
.global _proxy_midiOutGetVolume
_proxy_midiOutGetVolume:
    jmp *(_g_winmm_procs + 320)
.global _proxy_midiOutLongMsg
_proxy_midiOutLongMsg:
    jmp *(_g_winmm_procs + 324)
.global _proxy_midiOutMessage
_proxy_midiOutMessage:
    jmp *(_g_winmm_procs + 328)
.global _proxy_midiOutOpen
_proxy_midiOutOpen:
    jmp *(_g_winmm_procs + 332)
.global _proxy_midiOutPrepareHeader
_proxy_midiOutPrepareHeader:
    jmp *(_g_winmm_procs + 336)
.global _proxy_midiOutReset
_proxy_midiOutReset:
    jmp *(_g_winmm_procs + 340)
.global _proxy_midiOutSetVolume
_proxy_midiOutSetVolume:
    jmp *(_g_winmm_procs + 344)
.global _proxy_midiOutShortMsg
_proxy_midiOutShortMsg:
    jmp *(_g_winmm_procs + 348)
.global _proxy_midiOutUnprepareHeader
_proxy_midiOutUnprepareHeader:
    jmp *(_g_winmm_procs + 352)
.global _proxy_midiStreamClose
_proxy_midiStreamClose:
    jmp *(_g_winmm_procs + 356)
.global _proxy_midiStreamOpen
_proxy_midiStreamOpen:
    jmp *(_g_winmm_procs + 360)
.global _proxy_midiStreamOut
_proxy_midiStreamOut:
    jmp *(_g_winmm_procs + 364)
.global _proxy_midiStreamPause
_proxy_midiStreamPause:
    jmp *(_g_winmm_procs + 368)
.global _proxy_midiStreamPosition
_proxy_midiStreamPosition:
    jmp *(_g_winmm_procs + 372)
.global _proxy_midiStreamProperty
_proxy_midiStreamProperty:
    jmp *(_g_winmm_procs + 376)
.global _proxy_midiStreamRestart
_proxy_midiStreamRestart:
    jmp *(_g_winmm_procs + 380)
.global _proxy_midiStreamStop
_proxy_midiStreamStop:
    jmp *(_g_winmm_procs + 384)
.global _proxy_mixerClose
_proxy_mixerClose:
    jmp *(_g_winmm_procs + 388)
.global _proxy_mixerGetControlDetailsA
_proxy_mixerGetControlDetailsA:
    jmp *(_g_winmm_procs + 392)
.global _proxy_mixerGetControlDetailsW
_proxy_mixerGetControlDetailsW:
    jmp *(_g_winmm_procs + 396)
.global _proxy_mixerGetDevCapsA
_proxy_mixerGetDevCapsA:
    jmp *(_g_winmm_procs + 400)
.global _proxy_mixerGetDevCapsW
_proxy_mixerGetDevCapsW:
    jmp *(_g_winmm_procs + 404)
.global _proxy_mixerGetID
_proxy_mixerGetID:
    jmp *(_g_winmm_procs + 408)
.global _proxy_mixerGetLineControlsA
_proxy_mixerGetLineControlsA:
    jmp *(_g_winmm_procs + 412)
.global _proxy_mixerGetLineControlsW
_proxy_mixerGetLineControlsW:
    jmp *(_g_winmm_procs + 416)
.global _proxy_mixerGetLineInfoA
_proxy_mixerGetLineInfoA:
    jmp *(_g_winmm_procs + 420)
.global _proxy_mixerGetLineInfoW
_proxy_mixerGetLineInfoW:
    jmp *(_g_winmm_procs + 424)
.global _proxy_mixerGetNumDevs
_proxy_mixerGetNumDevs:
    jmp *(_g_winmm_procs + 428)
.global _proxy_mixerMessage
_proxy_mixerMessage:
    jmp *(_g_winmm_procs + 432)
.global _proxy_mixerOpen
_proxy_mixerOpen:
    jmp *(_g_winmm_procs + 436)
.global _proxy_mixerSetControlDetails
_proxy_mixerSetControlDetails:
    jmp *(_g_winmm_procs + 440)
.global _proxy_mmDrvInstall
_proxy_mmDrvInstall:
    jmp *(_g_winmm_procs + 444)
.global _proxy_mmGetCurrentTask
_proxy_mmGetCurrentTask:
    jmp *(_g_winmm_procs + 448)
.global _proxy_mmTaskBlock
_proxy_mmTaskBlock:
    jmp *(_g_winmm_procs + 452)
.global _proxy_mmTaskCreate
_proxy_mmTaskCreate:
    jmp *(_g_winmm_procs + 456)
.global _proxy_mmTaskSignal
_proxy_mmTaskSignal:
    jmp *(_g_winmm_procs + 460)
.global _proxy_mmTaskYield
_proxy_mmTaskYield:
    jmp *(_g_winmm_procs + 464)
.global _proxy_mmioAdvance
_proxy_mmioAdvance:
    jmp *(_g_winmm_procs + 468)
.global _proxy_mmioAscend
_proxy_mmioAscend:
    jmp *(_g_winmm_procs + 472)
.global _proxy_mmioClose
_proxy_mmioClose:
    jmp *(_g_winmm_procs + 476)
.global _proxy_mmioCreateChunk
_proxy_mmioCreateChunk:
    jmp *(_g_winmm_procs + 480)
.global _proxy_mmioDescend
_proxy_mmioDescend:
    jmp *(_g_winmm_procs + 484)
.global _proxy_mmioFlush
_proxy_mmioFlush:
    jmp *(_g_winmm_procs + 488)
.global _proxy_mmioGetInfo
_proxy_mmioGetInfo:
    jmp *(_g_winmm_procs + 492)
.global _proxy_mmioInstallIOProcA
_proxy_mmioInstallIOProcA:
    jmp *(_g_winmm_procs + 496)
.global _proxy_mmioInstallIOProcW
_proxy_mmioInstallIOProcW:
    jmp *(_g_winmm_procs + 500)
.global _proxy_mmioOpenA
_proxy_mmioOpenA:
    jmp *(_g_winmm_procs + 504)
.global _proxy_mmioOpenW
_proxy_mmioOpenW:
    jmp *(_g_winmm_procs + 508)
.global _proxy_mmioRead
_proxy_mmioRead:
    jmp *(_g_winmm_procs + 512)
.global _proxy_mmioRenameA
_proxy_mmioRenameA:
    jmp *(_g_winmm_procs + 516)
.global _proxy_mmioRenameW
_proxy_mmioRenameW:
    jmp *(_g_winmm_procs + 520)
.global _proxy_mmioSeek
_proxy_mmioSeek:
    jmp *(_g_winmm_procs + 524)
.global _proxy_mmioSendMessage
_proxy_mmioSendMessage:
    jmp *(_g_winmm_procs + 528)
.global _proxy_mmioSetBuffer
_proxy_mmioSetBuffer:
    jmp *(_g_winmm_procs + 532)
.global _proxy_mmioSetInfo
_proxy_mmioSetInfo:
    jmp *(_g_winmm_procs + 536)
.global _proxy_mmioStringToFOURCCA
_proxy_mmioStringToFOURCCA:
    jmp *(_g_winmm_procs + 540)
.global _proxy_mmioStringToFOURCCW
_proxy_mmioStringToFOURCCW:
    jmp *(_g_winmm_procs + 544)
.global _proxy_mmioWrite
_proxy_mmioWrite:
    jmp *(_g_winmm_procs + 548)
.global _proxy_mmsystemGetVersion
_proxy_mmsystemGetVersion:
    jmp *(_g_winmm_procs + 552)
.global _proxy_mod32Message
_proxy_mod32Message:
    jmp *(_g_winmm_procs + 556)
.global _proxy_mxd32Message
_proxy_mxd32Message:
    jmp *(_g_winmm_procs + 560)
.global _proxy_sndPlaySoundA
_proxy_sndPlaySoundA:
    jmp *(_g_winmm_procs + 564)
.global _proxy_sndPlaySoundW
_proxy_sndPlaySoundW:
    jmp *(_g_winmm_procs + 568)
.global _proxy_tid32Message
_proxy_tid32Message:
    jmp *(_g_winmm_procs + 572)
.global _proxy_timeBeginPeriod
_proxy_timeBeginPeriod:
    jmp *(_g_winmm_procs + 576)
.global _proxy_timeEndPeriod
_proxy_timeEndPeriod:
    jmp *(_g_winmm_procs + 580)
.global _proxy_timeGetDevCaps
_proxy_timeGetDevCaps:
    jmp *(_g_winmm_procs + 584)
.global _proxy_timeGetSystemTime
_proxy_timeGetSystemTime:
    jmp *(_g_winmm_procs + 588)
.global _proxy_timeGetTime
_proxy_timeGetTime:
    jmp *(_g_winmm_procs + 592)
.global _proxy_timeKillEvent
_proxy_timeKillEvent:
    jmp *(_g_winmm_procs + 596)
.global _proxy_timeSetEvent
_proxy_timeSetEvent:
    jmp *(_g_winmm_procs + 600)
.global _proxy_waveInAddBuffer
_proxy_waveInAddBuffer:
    jmp *(_g_winmm_procs + 604)
.global _proxy_waveInClose
_proxy_waveInClose:
    jmp *(_g_winmm_procs + 608)
.global _proxy_waveInGetDevCapsA
_proxy_waveInGetDevCapsA:
    jmp *(_g_winmm_procs + 612)
.global _proxy_waveInGetDevCapsW
_proxy_waveInGetDevCapsW:
    jmp *(_g_winmm_procs + 616)
.global _proxy_waveInGetErrorTextA
_proxy_waveInGetErrorTextA:
    jmp *(_g_winmm_procs + 620)
.global _proxy_waveInGetErrorTextW
_proxy_waveInGetErrorTextW:
    jmp *(_g_winmm_procs + 624)
.global _proxy_waveInGetID
_proxy_waveInGetID:
    jmp *(_g_winmm_procs + 628)
.global _proxy_waveInGetNumDevs
_proxy_waveInGetNumDevs:
    jmp *(_g_winmm_procs + 632)
.global _proxy_waveInGetPosition
_proxy_waveInGetPosition:
    jmp *(_g_winmm_procs + 636)
.global _proxy_waveInMessage
_proxy_waveInMessage:
    jmp *(_g_winmm_procs + 640)
.global _proxy_waveInOpen
_proxy_waveInOpen:
    jmp *(_g_winmm_procs + 644)
.global _proxy_waveInPrepareHeader
_proxy_waveInPrepareHeader:
    jmp *(_g_winmm_procs + 648)
.global _proxy_waveInReset
_proxy_waveInReset:
    jmp *(_g_winmm_procs + 652)
.global _proxy_waveInStart
_proxy_waveInStart:
    jmp *(_g_winmm_procs + 656)
.global _proxy_waveInStop
_proxy_waveInStop:
    jmp *(_g_winmm_procs + 660)
.global _proxy_waveInUnprepareHeader
_proxy_waveInUnprepareHeader:
    jmp *(_g_winmm_procs + 664)
.global _proxy_waveOutBreakLoop
_proxy_waveOutBreakLoop:
    jmp *(_g_winmm_procs + 668)
.global _proxy_waveOutClose
_proxy_waveOutClose:
    jmp *(_g_winmm_procs + 672)
.global _proxy_waveOutGetDevCapsA
_proxy_waveOutGetDevCapsA:
    jmp *(_g_winmm_procs + 676)
.global _proxy_waveOutGetDevCapsW
_proxy_waveOutGetDevCapsW:
    jmp *(_g_winmm_procs + 680)
.global _proxy_waveOutGetErrorTextA
_proxy_waveOutGetErrorTextA:
    jmp *(_g_winmm_procs + 684)
.global _proxy_waveOutGetErrorTextW
_proxy_waveOutGetErrorTextW:
    jmp *(_g_winmm_procs + 688)
.global _proxy_waveOutGetID
_proxy_waveOutGetID:
    jmp *(_g_winmm_procs + 692)
.global _proxy_waveOutGetNumDevs
_proxy_waveOutGetNumDevs:
    jmp *(_g_winmm_procs + 696)
.global _proxy_waveOutGetPitch
_proxy_waveOutGetPitch:
    jmp *(_g_winmm_procs + 700)
.global _proxy_waveOutGetPlaybackRate
_proxy_waveOutGetPlaybackRate:
    jmp *(_g_winmm_procs + 704)
.global _proxy_waveOutGetPosition
_proxy_waveOutGetPosition:
    jmp *(_g_winmm_procs + 708)
.global _proxy_waveOutGetVolume
_proxy_waveOutGetVolume:
    jmp *(_g_winmm_procs + 712)
.global _proxy_waveOutMessage
_proxy_waveOutMessage:
    jmp *(_g_winmm_procs + 716)
.global _proxy_waveOutOpen
_proxy_waveOutOpen:
    jmp *(_g_winmm_procs + 720)
.global _proxy_waveOutPause
_proxy_waveOutPause:
    jmp *(_g_winmm_procs + 724)
.global _proxy_waveOutPrepareHeader
_proxy_waveOutPrepareHeader:
    jmp *(_g_winmm_procs + 728)
.global _proxy_waveOutReset
_proxy_waveOutReset:
    jmp *(_g_winmm_procs + 732)
.global _proxy_waveOutRestart
_proxy_waveOutRestart:
    jmp *(_g_winmm_procs + 736)
.global _proxy_waveOutSetPitch
_proxy_waveOutSetPitch:
    jmp *(_g_winmm_procs + 740)
.global _proxy_waveOutSetPlaybackRate
_proxy_waveOutSetPlaybackRate:
    jmp *(_g_winmm_procs + 744)
.global _proxy_waveOutSetVolume
_proxy_waveOutSetVolume:
    jmp *(_g_winmm_procs + 748)
.global _proxy_waveOutUnprepareHeader
_proxy_waveOutUnprepareHeader:
    jmp *(_g_winmm_procs + 752)
.global _proxy_waveOutWrite
_proxy_waveOutWrite:
    jmp *(_g_winmm_procs + 756)
.global _proxy_wid32Message
_proxy_wid32Message:
    jmp *(_g_winmm_procs + 760)
.global _proxy_wod32Message
_proxy_wod32Message:
    jmp *(_g_winmm_procs + 764)
