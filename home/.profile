# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.
# see /usr/share/doc/bash/examples/startup-files for examples.
# the files are located in the bash-doc package.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# if running bash
if [ -n "$BASH_VERSION" ]; then
    # include .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
	. "$HOME/.bashrc"
    fi
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/bin" ] ; then
    PATH="$HOME/bin:$PATH"
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi

# Start sway automatically after logging in on a text console (added).
# tty6 is left as a plain shell for rescue (Ctrl+Alt+F6).
if [ -z "$WAYLAND_DISPLAY" ] && [ -z "$SSH_TTY" ]; then
    case "$(tty)" in
        /dev/tty6) ;;
        /dev/tty[0-9]*)
            mkdir -p "$HOME/.local/state"
            exec sway > "$HOME/.local/state/sway.log" 2>&1
            ;;
    esac
fi
