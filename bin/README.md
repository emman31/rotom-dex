# The bin folder
include the bin folder in your PATH variable.
in .profile, add (change $HOME/rotom-dex for the path to your local project.):

```bash
if [ -d "$HOME/rotom-dex/bin" ] ; then
    PATH="$HOME/rotom-dex/bin:$PATH"
fi
```