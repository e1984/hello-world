on run {input, parameters}

	tell application "Finder"
		repeat with inputFolder in input
			-- Coerce input to alias to ensure we can work with it
			set inputFolderAlias to inputFolder as alias
			set inputFolderPath to POSIX path of inputFolderAlias

			-- 1. Create "Consolidated Media" folder
			set destFolderName to "Consolidated Media"
			set destFolderPath to inputFolderPath & destFolderName & "/"

			if not (exists folder (destFolderPath as POSIX file)) then
				make new folder at inputFolderAlias with properties {name:destFolderName}
			end if

			set destFolderAlias to (destFolderPath as POSIX file) as alias

			-- 2. Find all files (excluding the destination folder itself to prevent loops)
			-- We use 'find' command for speed and reliability in getting all paths recursively
			-- We exclude the destination path
			set cmd to "find " & quoted form of inputFolderPath & " -type f -not -path " & quoted form of (destFolderPath & "*")

			try
				set filePathsRaw to do shell script cmd
				if filePathsRaw is "" then
					set filePaths to {}
				else
					set filePaths to paragraphs of filePathsRaw
				end if
			on error
				set filePaths to {}
			end try

			repeat with filePath in filePaths
				-- Check if file is media (image or video)
				set isMedia to false
				try
					-- Use mdls to check the UTI tree. This covers "any" image or video recognized by the system.
					-- kMDItemContentTypeTree usually contains "public.image" or "public.movie" for media files.
					set utiTree to do shell script "mdls -name kMDItemContentTypeTree -raw " & quoted form of filePath
					if (utiTree contains "public.image") or (utiTree contains "public.movie") then
						set isMedia to true
					end if
				on error
					-- If mdls fails, ignore file
					set isMedia to false
				end try

				if isMedia then
					set sourceFile to (POSIX file filePath) as alias

					-- Prepare for Name Collision Handling
					set fileName to name of sourceFile
					set fileExt to name extension of sourceFile

					-- Handle files with no extension
					if fileExt is missing value then
						set fileExt to ""
						set baseName to fileName
						set dotExt to ""
					else if fileExt is "" then
						set baseName to fileName
						set dotExt to ""
					else
						-- Strip extension from filename to get baseName
						-- name is "image.jpg", ext is "jpg". base is characters 1 thru (length - ext_length - 1)
						set baseName to text 1 thru -((length of fileExt) + 2) of fileName
						set dotExt to "." & fileExt
					end if

					set newName to fileName
					set counter to 1

					-- Check if file with this name exists in destination
					repeat while (exists file newName of destFolderAlias)
						set newName to baseName & "-" & counter & dotExt
						set counter to counter + 1
					end repeat

					-- Move and Rename if necessary
					try
						-- 'move' with 'properties {name:...}' handles the rename during move
						move sourceFile to destFolderAlias with properties {name:newName}
					on error errMsg
						-- If move fails, we log it (or in this case, skip)
					end try

				end if
			end repeat

			-- 3. Delete empty folders
			-- We use 'find' to get all directories, sorted by depth (deepest first)
			-- This ensures we delete empty child folders before checking their parents.
			set cmdDirs to "find " & quoted form of inputFolderPath & " -type d -not -path " & quoted form of (destFolderPath & "*") & " -depth"
			try
				set dirPathsRaw to do shell script cmdDirs
				if dirPathsRaw is "" then
					set dirPaths to {}
				else
					set dirPaths to paragraphs of dirPathsRaw
				end if
			on error
				set dirPaths to {}
			end try

			repeat with dirPath in dirPaths
				-- Skip the input root itself and strict checks to ensure we don't delete destination
				-- Remove trailing slash from destFolderPath for comparison if needed, though 'find' output usually lacks it.
				set destPathNoSlash to text 1 thru -2 of destFolderPath

				if (dirPath is not equal to inputFolderPath) and (dirPath is not equal to destPathNoSlash) then
					try
						set dirAlias to (POSIX file dirPath) as alias
						-- Check if folder is empty (0 items)
						if (count of items of dirAlias) is 0 then
							delete dirAlias -- Moves to Trash
						end if
					on error
						-- Folder might have been deleted already or permission issue
					end try
				end if
			end repeat

		end repeat
	end tell

	return input
end run
