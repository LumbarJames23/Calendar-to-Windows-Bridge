# MBER

## Overview

This script optimizes file retrieval speed by connecting Google Calendar with Windows-based local or server file systems. 

This system was designed to operate in a medical office environment that relies on Google Calendar for scheduling and a Windows file server within its EMR workflow. This is a legitimate and common architecture among private medical practices. Unfortunately, these two systems have no native connection. As a result, staff must manually navigate between calendar events to revelant files on the server by opening File Explorer, traversing the directory tree, and locating the appropriate file. MBER addresses this inefficiency by creating a clickable link that encodes the exact path to the appropriate file. In one click, the user can open the correct folder or document directly, eliminating the need for manual navigation and reducing workflow disruption.

This problem is not unique to the medical field. Any field that combines calendar-based scheduling with structured local or server-based file storage can encounter similar inefficiencies including law, real estate, consulting, and more. While simpler solutions exist, most rely on third-party dependencies that are incompatible with handling sensitive records. MBER uses exclusively native Windows components and Google's own infrastructure, allowing it to be be deployed effectively across these environments with little to no modification beyond configuration.

## Core Functionality

- Registers a custom `mber://` protocol in the Windows Registry
- Decodes and normalizes percent-encoded URLs into valid Windows file paths
- Validates decoded paths against a configured server whitelist
- Routes the path to appropriate local application (currently supports folders, Word docs, and PDFs)
- Logs each file access event with a timestamp and username

## Key Features

### Zero-Dependency Native Windows Architecture
- Built exclusively on Google infrastructure and native Windows components — wscript.exe, PowerShell, and the Windows Registry — with no third-party libraries, browser extensions, or external tools required

### Calendar-Native Workflow Integration
- Google Calendar only renders `http://` and `https://` links as clickable. To bridge from a web-based calendar to the local Windows file system, a custom protocol is registered in the Windows Registry under `HKEY_CLASSES_ROOT\mber`. When Chrome encounters an `mber://` link, Windows routes it to the registered handler — the same mechanism used by Zoom (`zoommtg://`) and Slack (`slack://`). A Google Apps Script acts as the intermediary, converting the standard `https://` Calendar link into an `mber://` redirect on the client side
- A single hyperlink in the event description replaces manual navigation entirely
- Compatible with any scheduling system that supports hyperlinks in event descriptions

### Security Design
- The PowerShell script validates that every incoming file path starts with the configured `SERVER` prefix before any operation is executed. This prevents any malicious or malformed links from accessing unauthorized files. This restricts the script to only open files within the authorized file server or directory and prevents malicious or malformed links from accessing unauthorized files 
- Audit Trail: Every file access event is logged with a timestamp and Windows username

### Speed Optimization
- End-to-end latency reduced from ~2000ms to ~200ms through iterative timing optimization and Apps Script HTML minimization

### Silent Execution
- The VBScript launcher uses wscript.exe with SW_HIDE to run PowerShell at the OS level with no visible window at any point in the execution chain
- Files open cleanly in the foreground with no visible intermediate steps

### Externalized Configuration
- All environment-specific values — server path, log location — are stored in a single plain text config file separate from the script logic
- Allows the system to adapt to new server structures or storage locations without modifying or redeploying any scripts

## How It Works

```
Google Calendar event
  (scheduling layer)
        ↓
   Chrome browser
        ↓
 Google Apps Script
  (hosted on Google)
        ↓
  mber:// protocol
  (custom, Windows)
        ↓
  wscript.exe + VBScript
  (silent launcher)
        ↓
  PowerShell script
  (parses path, opens file)
        ↓
 File Explorer / Word / PDF viewer
  (EMR / record layer)
```

## Files

| File | Description |
|---|---|
| `mber_config.txt` | Configuration — set your server path and log location |
| `open_mber.ps1` | PowerShell script — parses the URL and opens files/folders |
| `open_mber.vbs` | VBScript silent launcher — closes Chrome tab and runs PowerShell invisibly |
| `open_mber.bat` | Batch file launcher (alternative to VBScript) |
| `mber_protocol.reg` | Registers the `mber://` custom protocol in the Windows Registry |
| `apps_script.js` | Google Apps Script — builds links and handles redirects |

## Prerequisites

Windows OS with administrator access (required to write to `HKEY_CLASSES_ROOT`), Google Chrome, Microsoft Word (for `.docx` routing), and a Google account with Apps Script access.

The scripts folder (`MBER\`) can live locally or on a network file server, depending on your setup:

- **Local** (`C:\MBER\`)
- **Network** (`\\YOUR_SERVER_NAME\MBER\`)
- **OneDrive** (`C:\Users\YOUR_USERNAME\OneDrive\MBER\`)

## Setup

### Windows Setup

#### Step 1 — Create the MBER folder

Choose your deployment location:

```
Local:    C:\MBER\
Network:  \\YOUR_SERVER_NAME\MBER\
OneDrive: C:\Users\YOUR_USERNAME\OneDrive\MBER\
```

#### Step 2 — Edit `mber_config.txt`

**Local:**
```ini
SERVER=C:\MBER
LOG_PATH=C:\MBER\mber_open_log.txt
```

**Network:**
```ini
SERVER=\\YOUR_SERVER_NAME
LOG_PATH=\\YOUR_SERVER_NAME\MBER\mber_open_log.txt
```

**OneDrive:**
```ini
SERVER=C:\Users\YOUR_USERNAME\OneDrive
LOG_PATH=C:\Users\YOUR_USERNAME\OneDrive\MBER\mber_open_log.txt
```

#### Step 3 — Save `open_mber.ps1`

No changes needed. Save as-is to your MBER folder.

#### Step 4 — Edit `open_mber.vbs`

Replace `YOUR_SCRIPT_PATH` with your MBER folder path:

```
Local:    C:\MBER
Network:  \\YOUR_SERVER_NAME\MBER
OneDrive: C:\Users\YOUR_USERNAME\OneDrive\MBER
```

For network paths, also change `-File` to `-Command "& '\\YOUR_SERVER_NAME\MBER\open_mber.ps1'"`.

#### Step 5 — Edit `mber_protocol.reg`

Replace `YOUR_SCRIPT_PATH` with your MBER folder path using double backslashes:

**Local:**
```reg
@="wscript.exe \"C:\\MBER\\open_mber.vbs\" \"%1\""
```

**Network:**
```reg
@="wscript.exe \"\\\\YOUR_SERVER_NAME\\MBER\\open_mber.vbs\" \"%1\""
```

**OneDrive:**
```reg
@="wscript.exe \"C:\\Users\\YOUR_USERNAME\\OneDrive\\MBER\\open_mber.vbs\" \"%1\""
```

#### Step 6 — Run `mber_protocol.reg`

Double-click → **Yes** → **OK**. Requires administrator privileges. Run once per machine.

### Google Apps Script Setup

#### Step 1 — Deploy `apps_script.js`

1. Go to [script.google.com](https://script.google.com)
2. Create a new project named `MBER Opener`
3. Paste the contents of `apps_script.js`
4. Press `Ctrl+S`
5. Click **Deploy → New deployment → Web app**
6. Set **Who has access** to **Anyone**
7. Click **Deploy → Authorize access → Allow**
8. Copy the `/exec` URL — share this with all users

#### Step 2 — Set up the keepWarm trigger

Google Apps Script incurs a cold-start delay of 1–3 seconds if it hasn't been called recently. A time-driven trigger prevents this.

1. Click the clock icon in the left sidebar
2. Click **Add Trigger**
3. Function: **keepWarm** — Time-driven — Minutes timer — Every 10 minutes
4. Click **Save**

### Create Calendar Links Setup

#### Step 1 — Generate a link

1. Visit your Apps Script `/exec` URL
2. Paste a Windows path into the link builder
3. Click **Generate Link**
4. Copy the link into a Google Calendar event description

## Usage

1. Open a Google Calendar event
2. Click the `https://script.google.com/...` link
3. A Chrome tab opens briefly and closes automatically
4. The appropriate file or folder opens

Supported file types:

- Folders → Windows Explorer (opens the patient or case folder directly)
- `.docx` / `.doc` → Microsoft Word
- `.pdf` → default PDF viewer
- All others files → system default app

## Troubleshooting

| Error | Fix |
|---|---|
| "Config file not found" | Make sure `mber_config.txt` is in the same folder as `open_mber.ps1` |
| "Blocked: path is not on authorized server" | Check `SERVER=` in `mber_config.txt` matches your path prefix exactly |
| "Path not found" | Confirm the file exists and you are connected to the network/VPN |
| Nothing happens when clicking link | Re-run `mber_protocol.reg` and confirm `mber` key exists in `HKEY_CLASSES_ROOT` |
| Chrome tab doesn't close | Adjust `WScript.Sleep` values in `open_mber.vbs` |
| Script won't run from network path | Switch from `-File` to `-Command` in `open_mber.vbs` |

## About Me

I am Forrest. A ChangeLog and updated About Me section will be uploaded at a later date.
