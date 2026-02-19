# Media Consolidator Automator Workflow

This AppleScript consolidates all images and videos from a selected folder and its subfolders into a single "Consolidated Media" folder. It automatically handles naming collisions by renaming files (e.g., `photo-1.jpg`) and cleans up by moving empty subfolders to the Trash.

## Installation Instructions

### Option A: Create a Quick Action (Right-click menu)
This is the recommended method. It adds a menu item to Finder so you can right-click any folder to consolidate its media.

1.  Open the **Automator** app on your Mac (located in the Applications folder).
2.  Click **New Document**.
3.  Select **Quick Action** (called **Service** on older macOS versions) and click **Choose**.
4.  At the top of the workflow window, configure the settings:
    *   Set **Workflow receives current** to **folders**.
    *   Set **in** to **Finder**.
5.  In the Actions library on the left, search for **Run AppleScript**.
6.  Drag the **Run AppleScript** action into the workflow area on the right.
7.  **Delete all the default code** inside the action box.
8.  **Copy and paste** the full code from the `consolidate_media.applescript` file provided in this repository.
9.  Press **Command + S** (or File > Save) to save the workflow.
10. Name it **Consolidate Media**.

### Option B: Create an Application (Drag and Drop)
This method creates a standalone app. You can drag a folder onto this app to process it.

1.  Open **Automator**.
2.  Click **New Document**.
3.  Select **Application** and click **Choose**.
4.  Search for **Run AppleScript** in the library and drag it to the workflow area.
5.  **Delete the default code** and **paste** the code from `consolidate_media.applescript`.
6.  Press **Command + S** to save.
7.  Name it **Consolidate Media App** and save it to your Applications folder or Desktop.

## How to Use

### If you chose Option A (Quick Action):
1.  Navigate to a folder in **Finder** that contains the subfolders and media you want to consolidate.
2.  Right-click (or Control-click) on the folder.
3.  Select **Quick Actions** > **Consolidate Media**.
4.  The script will run. A gear icon may appear in the menu bar indicating it is processing.

### If you chose Option B (Application):
1.  Drag and drop the folder you want to process onto the **Consolidate Media App** icon.

## What Happens When It Runs?
1.  A new folder named **Consolidated Media** is created inside the selected folder.
2.  The script looks through all subfolders for files identified by macOS as "public.image" or "public.movie".
3.  It moves these files into **Consolidated Media**.
    *   If a file with the same name already exists, the new file is automatically renamed (e.g., `image.jpg` -> `image-1.jpg`).
4.  After moving files, it checks for empty subfolders and moves them to the **Trash**.
