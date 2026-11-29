an unfortunately heavily vibecoded example of how routing & splitting video w/ 2 audio tracks could work via mediamtx
with a healthy amount of gstreamer and ffmpeg

## how to run
if you're using nix then run `nix develop`. otherwise, figure out how to install all the dependencies at the right versions (I would be more specific, but am lazy sorry :c)

1. run `mediamtx` (if the constant error logs annoy you, figure out how to hide them with grep or something)
2. start streaming in obs to `srt://localhost:8890?streamid=publish:ingest/l-ob2/raw`.
3. wait ~20 seconds as it takes a moment for everything to get happy,
4. run `./slop_vis.sh` from another terminal and hope everything works

the entire program _will_ fall apart if you look at it wrong. worst case, stop streaming, kill mediamtx and slop_vis.sh and try again

## more info on obs setup
- in output > streaming, you need to enable multiple audio tracks (just 1 and 2)
- go to the obs audio mixer, click the gear and open the advanced mixer. make it so sources only play on channels where they should be heard (e.g. if a holding card has audio then don't put the audio onto channel 1)
    - channel 1 is TV audio
    - channel 2 is radio audio


## why is the mediamtx config so obtuse?
idk, the main benefit in my head would be introspection if something is going horrifically wrong (for example if the audio processing we do is making audio sound like trash)

## what needs to be done to make this roses:tm: MCR:c: ready:tm: :rocket: :rocket:
- un-vibecode, which sohuld be pretty simple. the ffmpeg command is pretty simple
    - I got the stream ids from `ffprobe -hide_banner -show_streams "srt://:8890?mode=listener"`, but very simply its just 0x00n, n=0 is the video, n=[1, 2] is audio (tv then radio)
    - gstreamer is a bit harder, and also there was a lot of whining from claude about not being able to stream out flac over mpeg-ts. I'm sure there's some incantation to make gstreamer play nice and send out MKV over SRT but I just wanted a quick and dirty demo
- replace both the ffmpeg script with a bash wrapper (like `./split.sh ingest/l-ob2/raw ingest/l-ob2/raw/tv_combined ingest/l-ob2/raw/radio_audio`) just so that when we convert to using the api instead of a hardcoded file its easier to reason with
- I'm not sure what the "right" way to do gstreamer here is. Originally i had a very strong preference towards one monolithic gstreamer process but then I realised gstreamer can pull srt so you don't *need* to.
    - the main thing is potentially writting a supervisor program to allow changing eq and dynamics on the fly. in a monolith that would be easy because we could just spin up a flask server or something. if we do lots idk, maybe something cursed with a message queue?
- just generally make the whole thing less fragile. I'm pretty sure this straight up just doesn't work if a publisher disconnects then reconnects. but again was trying to get a minimal example down