-- Open in nvim: a Finder double-click on a text or code file opens it in nvim in Herdr (herdr-nvim).
on open theFiles
	set helper to POSIX path of (path to home folder) & ".local/bin/herdr-nvim"
	repeat with f in theFiles
		do shell script quoted form of helper & " " & quoted form of (POSIX path of f) & " >/dev/null 2>&1"
	end repeat
end open

on run
	do shell script quoted form of (POSIX path of (path to home folder) & ".local/bin/herdr-app") & " >/dev/null 2>&1 &"
end run
