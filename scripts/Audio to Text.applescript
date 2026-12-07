on run {input, parameters}
	-- здесь указываем модель: tiny, base, small, medium, large-v2
	set whisperModel to "tiny"
	
	repeat with inputFile in input
		set posixPath to POSIX path of inputFile
		set outputDir to do shell script "dirname " & quoted form of posixPath
		
		-- имя файла без расширения
		set fileNameWithExt to do shell script "basename " & quoted form of posixPath
		if fileNameWithExt contains "." then
			set AppleScript's text item delimiters to "."
			set fileName to text items 1 thru -2 of fileNameWithExt as text
			set AppleScript's text item delimiters to ""
		else
			set fileName to fileNameWithExt
		end if
		
		-- уведомление до обработки
		display notification "⌛ Обработка " & fileName & "..." with title "Audio to Text"
		
		-- запуск Whisper только для .txt
		do shell script "PATH=/opt/homebrew/bin:$PATH /opt/homebrew/bin/whisper " & quoted form of posixPath & " --model " & whisperModel & " --language Russian --output_dir " & quoted form of outputDir & " --output_format txt"
		
		-- уведомление после завершения
		display notification "✅ " & fileName & ".txt готов" with title "Audio to Text"
	end repeat
	return input
end run
