on run {input, parameters}
	repeat with inputFile in input
		set posixPath to POSIX path of (inputFile as alias)
		set outputPath to posixPath & "_compressed.mp4"
		
		-- 🛡️ Сжатие с профессиональными настройками
		do shell script "/opt/homebrew/bin/ffmpeg -i " & quoted form of posixPath & " -vcodec libx264 -crf 28 -preset fast -acodec aac -b:a 128k " & quoted form of outputPath & " -y -loglevel error"
		
		-- 📊 Размеры файлов
		set origSize to do shell script "du -h " & quoted form of posixPath & " | cut -f1"
		set compSize to do shell script "du -h " & quoted form of outputPath & " | cut -f1"
		
		display notification "✅ " & compSize & " (было " & origSize & ")" with title "Видео сжато"
	end repeat
	return input
end run
