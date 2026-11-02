#!/usr/bin/env bash

default_browser=$(xdg-settings get default-web-browser)

exec setsid uwsm-app -- gtk-launch "$default_browser" "$@"
