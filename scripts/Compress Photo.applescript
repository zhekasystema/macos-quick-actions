on run {input, parameters}
	repeat with inputFile in input
		set posixPath to POSIX path of (inputFile as alias)
		
		-- Формируем путь для нового файла (.webp)
		set outputPath to do shell script "echo " & quoted form of posixPath & " | sed 's/\\.[^.]*$/.webp/'"
		
		-- 📐 Получаем текущую ширину и высоту через встроенный sips
		set imgWidth to (do shell script "sips -g pixelWidth " & quoted form of posixPath & " | awk '/pixelWidth:/ {print $2}'") as integer
		set imgHeight to (do shell script "sips -g pixelHeight " & quoted form of posixPath & " | awk '/pixelHeight:/ {print $2}'") as integer
		
		-- 🧮 Рассчитываем пропорциональные размеры под максимум 750px
		set targetW to imgWidth
		set targetH to imgHeight
		
		if imgWidth > 750 or imgHeight > 750 then
			if imgWidth ≥ imgHeight then
				set targetW to 750
				set targetH to (imgHeight * 750) / imgWidth as integer
			else
				set targetH to 750
				set targetW to (imgWidth * 750) / imgHeight as integer
			end if
		end if
		
		-- 🚀 Сжатие через cwebp с точными пропорциональными размерами и удалением метаданных
		do shell script "/opt/homebrew/bin/cwebp -q 78 -m 6 -metadata none -resize " & targetW & " " & targetH & " " & quoted form of posixPath & " -o " & quoted form of outputPath
		
		-- 📊 Получаем размеры файлов
		set origSize to do shell script "du -h " & quoted form of posixPath & " | cut -f1"
		set compSize to do shell script "du -h " & quoted form of outputPath & " | cut -f1"
		
		display notification "✅ " & compSize & " (было " & origSize & ")" with title "WebP сжат (пропорции сохранены)"
	end repeat
	return input
end run