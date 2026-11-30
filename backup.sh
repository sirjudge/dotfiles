while getopts "biwpU" opt; do
    case $opt in
    b) backup=true ;;
    i) insert=true ;;
    w) work=true ;;
    p) personal=true ;;
    c) clean=true ;;
    ?)
        echo "Usage: $0 [-b]ackup [-i]nsert [-w]ork [-p]ersonal [-c]lean"
        exit 1
        ;;
    esac
done

if [ "$clean" = true ]; then
    rm -rf ./nvim/
    rm -rf ./niri/
    rm -rf ./hypr/
    rm -rf ./harper-ls/
    rm -rf ./quickshell/
    rm -rf ./fastfetch/
    rm -rf ./ghostty/
    rm -rf ./tmux/
    cp -r  ./zsh
    # keeping commented out for now to prevent overwrite of 
    # scripts I don't have locally
    # rm -rf ./scripts/
    # rm -rf ./starship.toml
    # rm -rf ./.zshrc
fi

if [ "$backup" = true ]; then
    # folders
    cp -r ~/.config/ghostty ./
    cp -r ~/.config/niri ./
    cp -r ~/.config/hypr ./
    cp -r ~/.config/quickshell ./
    cp -r ~/.config/tmux/tmux.conf ./tmux/tmux.conf
    cp -r ~/.config/scripts ./
    cp -r ~/.config/harper-ls ./
    cp -r ~/.config/fastfetch ./
    cp -r ~/.config/zsh ./
    cp -r ~/.config/nvim ./
    
    # individual files
    cp ~/.config/starship.toml ./
    cp ~/.zshrc ./
fi
if [ "$insert" = true ]; then
    cp -r ./nvim ~/.config/
    cp -r ./ghostty ~/.config/
fi
