## run command after disable SIP
```bash
echo "$(whoami) ALL=(root) NOPASSWD: sha256:$(shasum -a 256 $(which yabai) | cut -d " " -f 1) $(which yabai) --load-sa" | sudo tee /private/etc/sudoers.d/yabai
```

# changed Window managing tool
yabai + skhd to aerospace<br>
Because it is more easy to use, newly published and don't have to disable SIP.
