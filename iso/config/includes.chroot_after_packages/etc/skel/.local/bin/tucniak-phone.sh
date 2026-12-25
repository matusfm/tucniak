#!/bin/sh
# Telefon: LocalSend pre kazdy telefon vratane iPhonu,
# KDE Connect pre Android notifikacie a schranku. Jedna funkcia.
case "${1:-localsend}" in
  kde) exec kdeconnect-app ;;
  *) exec localsend_app ;;
esac
