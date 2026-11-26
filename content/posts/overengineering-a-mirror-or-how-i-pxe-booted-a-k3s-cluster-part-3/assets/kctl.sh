#!/bin/bash

TARGET=$1 # usb / rstp
MODE=$2 # play / rec
DELAY=${3:-0} # delay in seconds for play mode, default 0s

if [ "$TARGET" == "usb" ] && [ "$MODE" == "play" ]; then
    if [ "$DELAY" -gt 0 ]; then
        rm -f /tmp/video_buffer.raw
        ffmpeg -i /dev/video0 -vf "hflip" -preset ultrafast -pix_fmt uyvy422 -f rawvideo -r 30 /tmp/video_buffer.raw &
        FFMPEG_PID=$!
        sleep $DELAY
        ffplay -i /tmp/video_buffer.raw -f rawvideo -pixel_format uyvy422 -video_size 640x480 -framerate 30
        kill $FFMPEG_PID 2>/dev/null
        rm -f /tmp/video_buffer.raw
    else
        ffmpeg -i /dev/video0 -vf "hflip" -c:a copy -preset ultrafast -pix_fmt uyvy422 -f rawvideo - | ffplay -autoexit -max_delay 0 -max_probe_packets 1 -analyzeduration 0 -flags +low_delay -fflags +nobuffer -f rawvideo -pixel_format uyvy422 -video_size 640x480 -
    fi

elif [ "$TARGET" == "usb" ] && [ "$MODE" == "rec" ]; then
    ffmpeg -i /dev/video0 -vf "hflip" -c:a copy -preset ultrafast -pix_fmt uyvy422 -f rawvideo - -f matroska -vf "hflip" "/home/user/rec/vid-$(date +"%FT%H%M%S").mkv" | ffplay -autoexit -max_delay 0 -max_probe_packets 1 -analyzeduration 0 -flags +low_delay -fflags +nobuffer -f rawvideo -pixel_format uyvy422 -video_size 640x480 -

elif [ "$TARGET" == "rtsp" ] && [ "$MODE" == "rec" ]; then
    ffmpeg -vsync 2 -rtsp_transport tcp -i rtsp://user:password@10.10.200.4:8554/kinect "/home/user/rec/vid-$(date +"%FT%H%M%S").mkv"

fi
