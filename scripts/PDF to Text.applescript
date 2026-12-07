on run {input, parameters}
	repeat with inputFile in input
		set posixPath to POSIX path of inputFile
		set outputDir to do shell script "dirname " & quoted form of posixPath
		set fileName to do shell script "basename " & quoted form of posixPath & " .pdf"
		set ocrText to ""
		
		repeat with pageNum from 0 to 99
			set pageNumText to pageNum as text
			
			try
				set pageText to do shell script "PATH=/opt/homebrew/bin:$PATH; " & ¬
					"/opt/homebrew/bin/magick " & quoted form of posixPath & "[" & pageNumText & "] png:- | " & ¬
					"/opt/homebrew/bin/tesseract stdin stdout -l rus+eng txt 2>/dev/null"
				
				set ocrText to ocrText & pageText & return & return
			end try
			
		end repeat
		
		set finalTxt to outputDir & "/" & fileName & "_FULL_ocr.txt"
		do shell script "echo " & quoted form of ocrText & " > " & quoted form of finalTxt
		
		display notification "✅ " & fileName & "_FULL_ocr.txt (ВСЕ страницы)" with title "PDF to Text"
	end repeat
	return input
end run
