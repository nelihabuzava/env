# Leader
`<Space>`

# Enter / Exit Insert mode
`<C-Space>`

# General
| Key | Name | Where set |
|---|---|---|
| `s` | Save file | Mine |

# Code Editing
| Key | Name | Where set |
|---|---|---|
| `<leader>/` | Toggle comment on current line / selected block (visual `V` mode) | Comment.nvim / Mine |
| `Tab` (visual `V` mode) | Indent selected lines | Mine (`indent-fold.lua`) |
| `S-Tab` (visual `V` mode) | Unindent selected lines | Mine (`indent-fold.lua`) |
| Add blank line below current | `;`            | Mine         |

# Yank (Copy) - Y
| Name                       | Command                 | Where set            |
|-----------------------------|--------------------------|-----------------------|
| Yank Lines                  | `yy`                     | Vim / Default         |
| Yank From Line to Line      | `:<start>,<end>y<enter>` | Vim / Default         |

# Find - F
| Name            | Command      | Where set            |
|-----------------|---------------|-----------------------|
| In current file | `/`          | Vim / Default          |
| `<leader>ff` | Search in files | Mine |
| `<leader>fp` | Search in project | Mine |
| `<leader>fr` | Resume last search | Mine |
| `<leader>fc` | Search in current directory | Mine |

# Search and Replace
| Name            | Command      | Where set            |
|-----------------|--------------|----------------------|
| In current file | `:%s/old-text/new-text/g` | Vim / Default |
| In many files | 1. `:vimgrep /old-text/g **/*.txt` 2. `:cdo s/old-text/new-text/gc` 3. `:wa` | Vim / Default |

# Autocompletion
| Name                | Command      | Where set                         |
|----------------------|---------------|------------------------------------|
| Navigate suggestions | `<Up>/<Down>` | Blink.Cmp / Default                |
| Select suggestion    | `<Tab>`     | Blink.Cmp / Default / VSCode keymap |

# Navigation - N
| Name                 | Command | Where set    |
|-----------------------|---------|---------------|
| Next / Forward Buffer | `<C-o>` | Vim / Default |
| Prev / Back Buffer    | `<C-i>` | Vim / Default |
| Go To Declaration | `<leader>nd` | Mine |
| Go to Prev LSP error | `[d` | Vim / Default |
| Go to Next LSP error | `]d` | Vim / Default |
| Show current buffer directory | `<leader>c` | Mine |
| Go to Prev TODO comment | `[t` | Mine |
| Go to Next TODO comment | `]t` | Mine |

# Navigation with Bookmarks
| Name                 | Command | Where set    |
|-----------------------|---------|---------------|
| Add/remove bookmark at current line | `mm` | vim-bookmarks |
| Jump to next bookmark in buffer | `mn` | vim-bookmarks |
| Jump to previous bookmark in buffer | `mp` | vim-bookmarks |
| Show all bookmarks (toggle) | `ma` | vim-bookmarks |
| Clear bookmarks in current buffer only | `mc` | vim-bookmarks |
| Clear bookmarks in all buffers | `mx` | vim-bookmarks |
| Show list of bookmarked files (harpoon) | `<C-e>` | Mine |
| Add a file to bookmarks (harpoon) | `<leader>a` | Mine |

# Tree map of a file
| Name | Command | Where set |
|---|---|---|
| Open tree map of a file | `<leader>m` | Mine |
| Go back in tree | `{` | Mine |
| Go forward in tree | `}` | Mine |

# Paths - P
| Name                            | Command      | Where set |
|-----------------------------------|--------------|------------|
| Copy Current Buffer Path          | `<leader>p`  | Mine       |
| Copy Current Buffer Relative Path | `<leader>r` | Mine       |

# Folding
| Name                          | Command      | Where set    |
|--------------------------------|---------------|---------------|
| Toggle a fold at the cursor    | `za`          | Vim / Default |
| Opens a fold at the cursor     | `zo`          | Vim / Default |
| Closes a fold under the cursor | `zc`          | Vim / Default |
| Move to start of open fold     | `[z`          | Vim / Default |
| Move to end of open fold       | `]z`          | Vim / Default |
| View cursor line (_helpful when folded_) | `zv` | Vim / Default |

# LSP
| Name                            | Command      | Where set |
|-----------------------------------|--------------|------------|
| Rename Variable | `<leader>er` | Mine |
| Show diagnostic info at cursor | `<leader>.` | Mine |
| Copy diagnostic info at cursor | `<leader>,` | Mine |
| Show hover info | `K` | Vim / Default |

# Terminal - T
| Name | Command | Where set |
|-|-|-|
| Toggle default terminal | `<C-\>` | toggleterm.nvim / Default |
| Toggle floating terminal (cd to buffer dir) | `<leader>tt` | Mine |
| Toggle horizontal terminal (cd to buffer dir) | `<leader>th` | Mine |
| Exit terminal mode | `<Esc><Esc>` | Mine |

# Quick Fix Window
| Name                            | Command      | Where set |
|-----------------------------------|--------------|------------|
| Quit current window | `q` | Mine |\n| Close Quickfix | `<leader>q` | Mine |

# Git - G
| Name | Command | Where set |
|-|-|-|
| Git Blame | `<leader>gb` | Mine |
| Git Open Commit URL | `<leader>go` | Mine |
| Open Neogit | `<leader>gg` | Mine |
| Neogit Commit | `<leader>gc` | Mine |
| Neogit: Stage item | `s` | Neogit / Default |
| Neogit: Stage all | `S` | Neogit / Default |
| Neogit: Unstage item | `u` | Neogit / Default |
| Neogit: Open commit popup | `c` | Neogit / Default |
| Neogit: Push | `P` then `p`| Neogit / Default |
| Neogit: Go to file | `<CR>` | Neogit / Default |
| Neogit: Open in split | `<C-x>` | Neogit / Default |
| Neogit: Open in vsplit | `<C-v>` | Neogit / Default |
| Neogit: Open in tab | `<C-t>` | Neogit / Default |
| Neogit: Refresh | `r` | Neogit / Default |
| Neogit: Discard changes | `x` | Neogit / Default |
| Neogit: Toggle diff (1/2/3/$) | `1` / `2` / `3` / `$` | Neogit / Default |
| Neogit: Close | `q` | Neogit / Default |

# Debug - D
| Name | Command | Where set |
|-|-|-|
| Toggle Breakpoint | `<leader>db` | Mine |
| Continue / Start Debug Execution | `<leader>dc` | Mine |
| Inspect Expression | `I` | Mine |

# Split Mode - <C-w>
| Name | Command | Where set |
|---|---|---|
| Vertically | `<C-w>v` | Vim / Default |
| Horizontally | `<C-w>s` | Vim / Default |
| Switch Window | `<C-w><hjkl>` | Vim / Default |
| Close Active Split | `<C-w>c` | Vim / Default |

# Explorer Mode - :e
| Name | Command | Where set |
|---|---|---|
| New Directory | `d` | Vim / Default |
| New File | `%` | Vim / Default |
| Rename File | `R` | Vim / Default |
| Delete File | `D` | Vim / Default |

# Not set yet
UI - U
Toggle Zen Mode
Z
Toggle Tests (Run) Window
T, R
Toggle Services Window
S
Toggle Project Window
P
Toggle Commit Window
Q
Toggle Find Window
F
Close All Tool Windows
W
Copilot Chat
C
Toggle File Structure Window
F
Split Right
]
Split Down
[
Focus Editor
Esc

IDE, Interface – I
Settings
S


Testing - T
Run Current Test
C
Debug Nearest Test
D

Run – R
Run
R
Run Current Command
C

Git - Q
Toggle Commit Window
U
Rollback File
R
Next Difference
→
Previous Difference
←
Select File For Commit
Space
Focus Commit Message Window
C
Push
P
Blame / Annotate / Who is
W
Fetch Branches Updates
F
Switch Current Branch
S
Create New Branch
N
Show Commit Options
O

Navigation – N
Go to Line
L
Back
B
Open Projects
P

Search – F
Replace in File
R
    Replace Occurence
Alt + P
    Replace All Occurences
Alt + A
    Exclude Occurence
Alt + L

Go to End Of Line
Fn + Right Arrow
Go to Start Of Line
Fn + Left Arrow
Copy
Ctrl + C
Paste
Ctrl + V
Undo
Ctrl + Z
Redo
Ctrl + Y

Project View – P
Create New File
N
Create New TypeScript File
T
Rename
R
Focus On / Select Opened File
C

Other
Close Active Editor Tab
Ctrl + W
Close Other Tabs
Ctrl + O
Switch Tabs
Ctrl + Tab
Reopen Closed Tab
Ctrl + Shift + T


Snippets (Live Templates)
React - r
Component
rc
Use Hooks - u
State
rus
Callback
ruc
Effect
ruf
Memo
rum

Testing – t
General
Factory
tf
Business Owner
tbo
Unit - u
Unit File
tuf
Unit Asynchronous
tua
Unit Synchronous
tus
Unit Asynchronous Fail
tuaf
Unit Synchronous Fail
tusf
Integration - i
Integration File
tif
Interation
ti
Integration Validation
tiv











Export – e
Interface
ei
Default as const
edc
Named Export
en
Export Const
ec

Styles – s 
Import Constants
sic




Tiling Windows – <Windows/Super> key
Center (WebStorm)
C
Two Columns (Browser + Webstorm)
W
Minimize All Windows
D
2:1 V
E
Minimize Window
<down>
Maximize Vertically
V



