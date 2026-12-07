on run {input, parameters}
	-- ⚠️ Путь к вашему файлу ватермарка
	set watermarkPath to (POSIX path of (path to documents folder)) & "watermark.png"
	
	-- 🎛 Настройки размера и качества:
	set maxDimension to 1080 -- Максимальная ширина или высота (изменено с 750 на 1080)
	set watermarkScale to 0.3 -- Размер ватермарка (30% от ширины)
	set webpQuality to 88 -- Качество WebP (высокое для текста и интерфейсов)
	
	repeat with inputFile in input
		set posixPath to POSIX path of (inputFile as alias)
		
		-- 1. Финальный путь (.webp)
		set outputPath to do shell script "echo " & quoted form of posixPath & " | sed 's/\\.[^.]*$/.webp/'"
		
		-- 2. Временный файл в /tmp/
		set tempPath to "/tmp/wm_temp_" & (do shell script "date +%s") & ".png"
		
		try
			-- 📐 Получаем текущие размеры оригинала через sips
			set imgWidth to (do shell script "sips -g pixelWidth " & quoted form of posixPath & " | awk '/pixelWidth:/ {print $2}'") as integer
			set imgHeight to (do shell script "sips -g pixelHeight " & quoted form of posixPath & " | awk '/pixelHeight:/ {print $2}'") as integer
			
			-- 🧮 Рассчитываем пропорциональные размеры под максимум 1080px
			set targetW to imgWidth
			set targetH to imgHeight
			
			if imgWidth > maxDimension or imgHeight > maxDimension then
				if imgWidth ≥ imgHeight then
					set targetW to maxDimension
					set targetH to (imgHeight * maxDimension) / imgWidth as integer
				else
					set targetH to maxDimension
					set targetW to (imgWidth * maxDimension) / imgHeight as integer
				end if
			end if
			
			-- 🧮 Высчитываем ширину ватермарка (30% от новой ширины картинки)
			set wmWidth to (targetW * watermarkScale) as integer
			
			-- 🚀 ШАГ 1: Ресайз под 1080px и наложение ватермарка
			do shell script "/opt/homebrew/bin/magick " & quoted form of posixPath & " -resize " & targetW & "x" & targetH & " \\( " & quoted form of watermarkPath & " -resize " & wmWidth & "x -channel A -evaluate multiply 0.40 \\) -gravity SouthEast -geometry +40+40 -composite " & quoted form of tempPath
			
			-- 🚀 ШАГ 2: Сжатие в WebP с четкостью текста
			do shell script "/opt/homebrew/bin/cwebp -q " & webpQuality & " -m 6 -sharp_yuv -metadata none " & quoted form of tempPath & " -o " & quoted form of outputPath
			
			-- 🗑 ШАГ 3: Безопасное удаление временного файла
			do shell script "rm -f " & quoted form of tempPath
			
			-- 📊 Размеры файлов
			set origSize to do shell script "du -h " & quoted form of posixPath & " | cut -f1"
			set compSize to do shell script "du -h " & quoted form of outputPath & " | cut -f1"
			
			display notification "✅ " & compSize & " (было " & origSize & ")" with title "WebP 1080p готов"
			
		on error errMsg
			try
				do shell script "rm -f " & quoted form of tempPath
			end try
			display notification "❌ Ошибка: " & errMsg with title "Ошибка обработки"
		end try
		
	end repeat
	return input
end run