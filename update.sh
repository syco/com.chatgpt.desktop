#!/bin/bash

wget -c 'https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb'

_sha="$(sha256sum chatgpt_amd64.deb | awk '{print $1}')"

_version="$(ar p chatgpt_amd64.deb control.tar.xz | tar -xJOf - ./control | awk '/^Version/ {print $2}')"

_old_sha="$(jq -r '.modules[] | select(.name == "chatgpt") | .sources[] | select(.["dest-filename"] == "chatgpt.deb") | .sha256' com.chatgpt.desktop.json)"

rm -v chatgpt_amd64.deb

if [[ "${_old_sha}" != "${_sha}" ]]; then
  echo "New version: ${_version}"
  echo

  jq -r --arg ns "${_sha}" '(.modules[] | select(.name == "chatgpt") | .sources[] | select(.["dest-filename"] == "chatgpt.deb") | .sha256) = $ns' com.chatgpt.desktop.json | sponge com.chatgpt.desktop.json

  sed -i "/<releases>/a \ \ \ \ <release version=\"${_version}\" date=\"$(date -u +%F)\" \/>" com.chatgpt.desktop.metainfo.xml

  git diff
else
  echo "No new version"
fi

