#!/bin/bash

chmod 400 $HOME/.ssh/id_ed25519

# Store passphrase in the Keychain
# ssh-add --apple-use-keychain ~/.ssh/id_ed25519
