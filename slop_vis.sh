# this is also slop :(
gst-launch-1.0 \
  compositor name=comp background=black latency=200000000 \
    sink_0::xpos=0   sink_0::ypos=0 \
    sink_1::xpos=640 sink_1::ypos=0 \
    sink_2::xpos=640 sink_2::ypos=360 \
  ! video/x-raw,width=1280,height=720 ! videoconvert ! autovideosink \
  \
  srtsrc uri="srt://127.0.0.1:8890?streamid=read:sport/ranked_garfield_kart/video" ! queue ! decodebin name=d \
  \
  d. ! video/x-raw ! queue ! videoconvert ! videoscale add-borders=true ! \
    video/x-raw,width=640,height=360,pixel-aspect-ratio=1/1 ! \
    textoverlay text="SRT video" halignment=left valignment=top xpad=10 ypad=10 font-desc="Sans 9" shaded-background=true ! comp.sink_0 \
  \
  d. ! audio/x-raw ! queue ! audioconvert ! audioresample ! \
    spectrascope ! video/x-raw,width=640,height=360 ! videoconvert ! \
    textoverlay text="SRT audio (TV)" halignment=left valignment=top xpad=10 ypad=10 font-desc="Sans 9" shaded-background=true ! comp.sink_1 \
  \
  rtspsrc location="rtsp://127.0.0.1:8554/sport/ranked_garfield_kart/audio_only" protocols=tcp latency=200 ! queue ! decodebin ! \
    audioconvert ! audioresample ! \
    spectrascope ! video/x-raw,width=640,height=360 ! videoconvert ! \
    textoverlay text="RTSP audio_only (radio)" halignment=left valignment=top xpad=10 ypad=10 font-desc="Sans 9" shaded-background=true ! comp.sink_2