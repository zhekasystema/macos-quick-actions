on run {input, parameters}
	-- Настройки / Settings
	-- Папка reels2text с быстрой моделью (mlx-whisper + turbo). Если её нет, используется обычный whisper.
	set mlxDir to (POSIX path of (path to home folder)) & "reels2text"
	set whisperModel to "tiny" -- запасной вариант: tiny, base, small, medium
	set spokenLang to "ru"

	set mlxBin to mlxDir & "/.venv-mlx/bin/mlx_whisper"
	set mlxModel to mlxDir & "/models/turbo"
	set useMlx to (do shell script "[ -x " & quoted form of mlxBin & " ] && [ -f " & quoted form of (mlxModel & "/weights.safetensors") & " ] && echo yes || echo no")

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

		if useMlx is "yes" then
			-- быстрый вариант: mlx-whisper + large-v3-turbo
			do shell script "PATH=/opt/homebrew/bin:$PATH " & quoted form of mlxBin & " " & quoted form of posixPath & " --model " & quoted form of mlxModel & " --language " & spokenLang & " --output-format txt --output-dir " & quoted form of outputDir
		else
			-- запасной вариант: обычный whisper
			do shell script "PATH=/opt/homebrew/bin:$PATH /opt/homebrew/bin/whisper " & quoted form of posixPath & " --model " & whisperModel & " --language " & spokenLang & " --output_dir " & quoted form of outputDir & " --output_format txt"
		end if

		-- уведомление после завершения
		display notification "✅ " & fileName & ".txt готов" with title "Audio to Text"
	end repeat
	return input
end run
