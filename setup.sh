#!/bin/bash

# Back up real files that are in the way, but leave existing symlinks alone
# (re-running setup.sh just refreshes them below).
for f in .tmux.conf .vimrc .zshrc; do
    if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
        echo "Existing $f was found. Moving to ${f}_bak ...!"
        mv "$HOME/$f" "$HOME/${f}_bak"
    fi
done
if [ -f "$HOME/.config/gtk-4.0/gtk.css" ] && [ ! -L "$HOME/.config/gtk-4.0/gtk.css" ]; then
    echo "Existing gtk-4.0/gtk.css was found. Moving to gtk.css_bak ...!"
    mv "$HOME/.config/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css_bak"
fi
if [ -f "$HOME/.config/ghostty/config.ghostty" ] && [ ! -L "$HOME/.config/ghostty/config.ghostty" ]; then
    echo "Existing ghostty/config.ghostty was found. Moving to config.ghostty_bak ...!"
    mv "$HOME/.config/ghostty/config.ghostty" "$HOME/.config/ghostty/config.ghostty_bak"
fi

echo "Installing zsh..."
if ! command -v zsh >/dev/null 2>&1; then
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm zsh
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y zsh
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y zsh
    elif command -v apk >/dev/null 2>&1; then
        sudo apk add zsh
    elif command -v brew >/dev/null 2>&1; then
        brew install zsh
    else
        echo "No supported package manager found. Please install zsh manually."
    fi
else
    echo "zsh is already installed."
fi

echo "Installing zsh-autosuggestions and zsh-syntax-highlighting..."
if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm zsh-autosuggestions zsh-syntax-highlighting
elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y zsh-autosuggestions zsh-syntax-highlighting
elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y zsh-autosuggestions zsh-syntax-highlighting
elif command -v apk >/dev/null 2>&1; then
    sudo apk add zsh-autosuggestions zsh-syntax-highlighting
elif command -v brew >/dev/null 2>&1; then
    brew install zsh-autosuggestions zsh-syntax-highlighting
else
    echo "No supported package manager found. Please install zsh-autosuggestions and zsh-syntax-highlighting manually."
fi

# Extra completion definitions for tools zsh does not ship completions for.
# Not packaged everywhere, so a miss here must not fail the rest of the install.
echo "Installing zsh-completions (optional)..."
if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm zsh-completions || echo "zsh-completions unavailable, skipping."
elif command -v apk >/dev/null 2>&1; then
    sudo apk add zsh-completions || echo "zsh-completions unavailable, skipping."
elif command -v brew >/dev/null 2>&1; then
    brew install zsh-completions || echo "zsh-completions unavailable, skipping."
else
    echo "No zsh-completions package for this platform, skipping."
fi

# fzf backs the fzf plugin's Ctrl-R/Ctrl-T/Alt-C bindings - without it, oh-my-zsh
# fails to start with "Cannot find fzf installation directory." fd is optional
# (zshrc falls back to fzf's default find-based walk when it's missing), but
# install it too so file/dir pickers honour .gitignore as documented.
echo "Installing fzf and fd..."
if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm fzf fd
elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y fzf fd-find
    # Debian/Ubuntu ship the binary as `fdfind` - the name `fd` already belongs
    # to an unrelated package. Symlink it so zshrc's `command -v fd` finds it.
    if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
        mkdir -p ~/.local/bin
        ln -sfn "$(command -v fdfind)" ~/.local/bin/fd
    fi
elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y fzf fd-find
elif command -v apk >/dev/null 2>&1; then
    sudo apk add fzf fd
elif command -v brew >/dev/null 2>&1; then
    brew install fzf fd
else
    echo "No supported package manager found. Please install fzf and fd manually."
fi

# The command-not-found plugin needs pkgfile's file database on Arch; without a
# populated cache the plugin loads and silently does nothing.
if command -v pacman >/dev/null 2>&1; then
    echo "Installing pkgfile for command-not-found..."
    sudo pacman -S --needed --noconfirm pkgfile
    if [ -z "$(ls -A /var/cache/pkgfile 2>/dev/null)" ]; then
        echo "Populating the pkgfile database (first run, this downloads a few MB)..."
        sudo pkgfile --update
    fi
    sudo systemctl enable --now pkgfile-update.timer 2>/dev/null || true
fi

# vimrc and Vundle are for Vim, and zshrc makes it the EDITOR. Most systems
# have it already; Alpine and postmarketOS have only busybox vi.
echo "Installing vim..."
if ! command -v vim >/dev/null 2>&1; then
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm vim
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y vim
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y vim-enhanced
    elif command -v apk >/dev/null 2>&1; then
        sudo apk add vim
    elif command -v brew >/dev/null 2>&1; then
        brew install vim
    else
        echo "No supported package manager found. Please install vim manually."
    fi
else
    echo "vim is already installed."
fi

echo "Installing tmux..."
if ! command -v tmux >/dev/null 2>&1; then
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm tmux
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y tmux
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y tmux
    elif command -v apk >/dev/null 2>&1; then
        sudo apk add tmux
    elif command -v brew >/dev/null 2>&1; then
        brew install tmux
    else
        echo "No supported package manager found. Please install tmux manually."
    fi
else
    echo "tmux is already installed."
fi

echo "Installing clipboard tools (tmux copy -> system clipboard)..."
if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm wl-clipboard xclip
elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y wl-clipboard xclip
elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y wl-clipboard xclip
elif command -v apk >/dev/null 2>&1; then
    sudo apk add wl-clipboard xclip
elif command -v pbcopy >/dev/null 2>&1; then
    echo "macOS pbcopy is built in, nothing to install."
else
    echo "No supported package manager found. Please install wl-clipboard or xclip manually."
fi

# Ghostty is packaged on Arch and as a Homebrew cask. Debian/Ubuntu and Fedora
# have it only in third-party repos, so use the snap there rather than add one.
#
# It is a GTK app, so skip it on headless machines. Every desktop environment or
# window manager a display manager can start installs a session file, so their
# absence means no desktop. $DISPLAY / $WAYLAND_DISPLAY would not do: they are
# unset whenever setup.sh runs over SSH or from a text console, desktop or not.
# Not `ls dir1/*.desktop dir2/*.desktop`: that fails as soon as one of the two
# directories is missing, which on a Wayland-only desktop xsessions/ usually is.
echo "Installing Ghostty..."
if [ "$(uname)" != Darwin ] &&
    ! find /usr/share/wayland-sessions /usr/share/xsessions -name '*.desktop' 2>/dev/null | grep -q .; then
    echo "No desktop session found, skipping Ghostty."
elif ! command -v ghostty >/dev/null 2>&1; then
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm ghostty
    elif command -v brew >/dev/null 2>&1; then
        brew install --cask ghostty
    elif command -v snap >/dev/null 2>&1; then
        sudo snap install ghostty --classic
    else
        echo "No supported package manager found. See https://ghostty.org/docs/install."
    fi
else
    echo "Ghostty is already installed."
fi

echo "Installing oh-my-zsh..."
# When the installer fails (no zsh yet), the links below still create
# ~/.oh-my-zsh/custom/themes. That folder would then pass for an installed
# oh-my-zsh on the next run, and the installer refuses to install into it.
if [ -d "$HOME/.oh-my-zsh" ] && [ ! -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]; then
    echo "Incomplete ~/.oh-my-zsh was found. Moving to .oh-my-zsh_bak ...!"
    mv "$HOME/.oh-my-zsh" "$HOME/.oh-my-zsh_bak"
fi
if [ ! -d $HOME/.oh-my-zsh ]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
    echo "oh-my-zsh is already installed."
fi

echo "Creating links..."
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ln -sfn "$DIR/tmux.conf" ~/.tmux.conf
ln -sfn "$DIR/vimrc" ~/.vimrc
ln -sfn "$DIR/zshrc" ~/.zshrc
mkdir -p ~/.local/bin
ln -sfn "$DIR/clipboard-copy" ~/.local/bin/clipboard-copy
ln -sfn "$DIR/tmux-agent-status" ~/.local/bin/tmux-agent-status
ln -sfn "$DIR/tmux-claude-session" ~/.local/bin/tmux-claude-session
ln -sfn "$DIR/tmux-resurrect-restore" ~/.local/bin/tmux-resurrect-restore
# Link `infra` from a sibling (or ~/development) network-infrastructure checkout
# when present; infra resolves its repo root via readlink -f.
for _infra in "$(dirname "$DIR")/network-infrastructure/infra" "$HOME/development/network-infrastructure/infra"; do
    if [ -x "$_infra" ]; then
        ln -sfn "$_infra" ~/.local/bin/infra
        break
    fi
done
unset _infra
mkdir -p ~/.oh-my-zsh/custom/themes
ln -sfn "$DIR/dotfiles.zsh-theme" ~/.oh-my-zsh/custom/themes/dotfiles.zsh-theme
# GTK 4 reads this stylesheet once, at application start: GNOME Console has to
# be restarted before the header bar goes away.
mkdir -p ~/.config/gtk-4.0
ln -sfn "$DIR/gtk4.css" ~/.config/gtk-4.0/gtk.css
# config.ghostty is the name Ghostty 1.2+ looks for first. Press Ctrl+Shift+,
# in a running Ghostty to pick up changes.
mkdir -p ~/.config/ghostty
ln -sfn "$DIR/ghostty.conf" ~/.config/ghostty/config.ghostty
mkdir -p ~/.config/ghostty/themes
for theme in "$DIR"/ghostty-themes/*; do
    ln -sfn "$theme" ~/.config/ghostty/themes/"$(basename "$theme")"
done

# Console keeps its settings in gsettings rather than in a config file, so the
# font is set here instead. use-system-font has to go first: custom-font is
# ignored while it is true. font-scale, the Ctrl +/- zoom, is deliberately left
# alone - it is a per-session thing, not a preference.
KGX_FONT='Monospace 12'
if command -v gsettings >/dev/null 2>&1 &&
    gsettings writable org.gnome.Console custom-font >/dev/null 2>&1; then
    echo "Setting the GNOME Console font to $KGX_FONT..."
    gsettings set org.gnome.Console use-system-font false
    gsettings set org.gnome.Console custom-font "$KGX_FONT"
fi

# tmux-resurrect resumes each claude pane's own conversation only if claude
# tells the pane which one that is (see tmux-claude-session), and
# tmux-agent-status colours claude and agy panes/tabs by turn state and stamps
# a 1-2 word session topic onto claude, agy and hermes tabs. Both JSON files
# hold other user settings/hooks, so merge our entries in idempotently rather
# than linking a file over them.
CLAUDE_SETTINGS=~/.claude/settings.json
CLAUDE_HOOK="$HOME/.local/bin/tmux-claude-session record"
AGENT_STATUS_HOOK="$HOME/.local/bin/tmux-agent-status"
if command -v claude >/dev/null 2>&1; then
    if command -v jq >/dev/null 2>&1; then
        echo "Installing Claude Code hooks (tmux-resurrect + pane status/topic)..."
        mkdir -p ~/.claude
        [ -f "$CLAUDE_SETTINGS" ] || echo '{}' >"$CLAUDE_SETTINGS"
        tmp=$(mktemp "$CLAUDE_SETTINGS.XXXXXX")
        jq --arg rec "$CLAUDE_HOOK" --arg st "$AGENT_STATUS_HOOK" '
            def strip_prefix($p):
                [ (. // [])[]
                  | .hooks = [ (.hooks // [])[] | select((.command // "" | startswith($p)) | not) ]
                  | select((.hooks | length) > 0) ];
            .hooks = (.hooks // {}) |
            if any(.hooks.SessionStart[]?.hooks[]?; .command == $rec) then .
            else .hooks.SessionStart = (.hooks.SessionStart // []) + [{hooks: [{type: "command", command: $rec}]}]
            end |
            .hooks.SessionStart       = ((.hooks.SessionStart       | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude start")}]}]) |
            .hooks.UserPromptSubmit   = ((.hooks.UserPromptSubmit   | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude working")}]}]) |
            .hooks.PreToolUse         = ((.hooks.PreToolUse         | strip_prefix($st + " ")) + [{matcher: "AskUserQuestion|ExitPlanMode", hooks: [{type: "command", command: ($st + " claude ask")}]}]) |
            .hooks.Notification       = ((.hooks.Notification       | strip_prefix($st + " ")) + [{matcher: "permission_prompt|worker_permission_prompt|elicitation_dialog", hooks: [{type: "command", command: ($st + " claude ask")}]}]) |
            .hooks.PostToolUse        = ((.hooks.PostToolUse        | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude working")}]}]) |
            .hooks.PostToolUseFailure = ((.hooks.PostToolUseFailure | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude working")}]}]) |
            .hooks.Stop               = ((.hooks.Stop               | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude done")}]}]) |
            .hooks.StopFailure        = ((.hooks.StopFailure        | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude ask")}]}]) |
            .hooks.SessionEnd         = ((.hooks.SessionEnd         | strip_prefix($st + " ")) + [{hooks: [{type: "command", command: ($st + " claude clear")}]}])
        ' "$CLAUDE_SETTINGS" >"$tmp" && mv "$tmp" "$CLAUDE_SETTINGS" || rm -f "$tmp"
    else
        echo "jq not found: add Claude Code hooks for '$CLAUDE_HOOK' and '$AGENT_STATUS_HOOK' to $CLAUDE_SETTINGS by hand."
    fi
fi

AGY_HOOKS=~/.gemini/config/hooks.json
if command -v agy >/dev/null 2>&1; then
    if command -v jq >/dev/null 2>&1; then
        echo "Installing Antigravity CLI hooks for tmux pane status/topic..."
        mkdir -p ~/.gemini/config
        [ -f "$AGY_HOOKS" ] || echo '{}' >"$AGY_HOOKS"
        tmp=$(mktemp "$AGY_HOOKS.XXXXXX")
        jq --arg st "$AGENT_STATUS_HOOK" '
            ."tmux-agent-status" = {
                SessionStart:  [{type: "command", command: ($st + " agy clear"),   timeout: 5}],
                PreInvocation: [{type: "command", command: ($st + " agy working"), timeout: 5}],
                PreToolUse:    [{matcher: "ask_question", hooks: [{type: "command", command: ($st + " agy ask"),     timeout: 5}]}],
                PostToolUse:   [{matcher: "*",            hooks: [{type: "command", command: ($st + " agy working"), timeout: 5}]}],
                Stop:          [{type: "command", command: ($st + " agy stop"),    timeout: 5}]
            }
        ' "$AGY_HOOKS" >"$tmp" && mv "$tmp" "$AGY_HOOKS" || rm -f "$tmp"
    else
        echo "jq not found: add Antigravity CLI hooks for '$AGENT_STATUS_HOOK' to $AGY_HOOKS by hand."
    fi
fi

echo "Installing plugin managers..."
if [ ! -d "$HOME/.vim/bundle/Vundle.vim" ]; then
    git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
else
    echo "Vundle is already installed."
fi
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
else
    echo "tpm is already installed."
fi

# tpm only loads plugins that are already on disk; cloning tpm alone leaves
# tmux-resurrect & co. missing and silently inactive.
echo "Installing tmux plugins..."
if ! command -v tmux >/dev/null 2>&1; then
    echo "tmux not found, skipping. Install tmux and run ~/.tmux/plugins/tpm/bin/install_plugins."
else
    ~/.tmux/plugins/tpm/bin/install_plugins
    if tmux has-session 2>/dev/null; then
        echo "Reloading tmux config in the running server..."
        tmux source-file ~/.tmux.conf
    fi
fi

if command -v zsh >/dev/null 2>&1; then
    ZSH_PATH=$(command -v zsh)
    # chsh only takes a shell listed in /etc/shells. Where /bin and /usr/sbin
    # are links to /usr/bin (Alpine, postmarketOS), PATH order can find zsh
    # as /usr/sbin/zsh while /etc/shells lists /bin/zsh: use the listed name.
    for s in $(grep '^/.*/zsh$' /etc/shells 2>/dev/null); do
        if [ "$s" -ef "$ZSH_PATH" ]; then
            ZSH_PATH=$s
            break
        fi
    done
    if ! [ "$SHELL" -ef "$ZSH_PATH" ]; then
        echo "Setting zsh as the default shell..."
        chsh -s "$ZSH_PATH"
    fi
fi
