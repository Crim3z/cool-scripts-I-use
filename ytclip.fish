function ytclip
    # Ensure at least URL is provided
    if test (count $argv) -lt 1
        echo "Usage:"
        echo "  ytclip URL"
        echo "  ytclip URL FORMAT"
        echo "  ytclip URL START END"
        echo "  ytclip URL START END FORMAT"
        return 1
    end

    # Default values
    set url $argv[1]
    set start ""
    set end ""
    set format mp4

    # Parse arguments
    switch (count $argv)
        case 2
            # URL + FORMAT
            set format $argv[2]
        case 3
            # URL + START + END
            set start $argv[2]
            set end $argv[3]
        case 4
            # URL + START + END + FORMAT
            set start $argv[2]
            set end $argv[3]
            set format $argv[4]
    end

    # Validate format
    switch $format
        case mp4
            set format_selector "bestvideo[ext=mp4]+bestaudio[ext=m4a]/mp4"
        case webm
            set format_selector "bestvideo[ext=webm]+bestaudio[ext=webm]/webm"
        case mp3
            set format_selector bestaudio
        case best
            set format_selector best
        case '*'
            echo "Invalid format. Supported: mp4, webm, mp3, best"
            return 1
    end

    # ---- DOWNLOAD LOGIC ----

    # If MP3 (audio extraction)
    if test "$format" = mp3
        if test -n "$start" -a -n "$end"
            yt-dlp -f $format_selector \
                -x --audio-format mp3 \
                --download-sections "*$start-$end" \
                -o "%(title)s_clip.mp3" \
                $url
        else
            yt-dlp -f $format_selector \
                -x --audio-format mp3 \
                -o "%(title)s.mp3" \
                $url
        end
        return
    end

    # Video download
    if test -n "$start" -a -n "$end"
        yt-dlp -f $format_selector \
            --download-sections "*$start-$end" \
            -o "%(title)s_clip.$format" \
            $url
    else
        yt-dlp -f $format_selector \
            -o "%(title)s.$format" \
            $url
    end
end
