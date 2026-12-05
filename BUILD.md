    Here's what you need:

    Prerequisites
     1. SSH Key with access to TelegramMessenger/telegram-ios on GitLab
        (usually provided by Telegram Messenger team)
     2. Xcode (26+ required according to docs) for building
     3. Node.js (for hosting the agent UI)

    Setup Steps (if you have access)

## 1. Clone telegram-macos:
mkdir -p ~/telegram-macos && cd ~/telegram-macos                       
git clone https://github.com/TelegramMessenger/telegram-macos.git .    
git submodule update --i
git submodule update --init --recursive -- tools/agent-harness         

## 2. Build Dictator:

cd tools/agent-harness                                                 
# Install required tools                                               
brew install xcodes/xcodecmdline/xcodes                                
brew install gnupg gpg-agent                                           
gpg --connect-agent 'KEYMO
                                                                             
# Build                                                                
./build.sh                                                             

## 3. Copy to Applications:
cp -R tools/agent-harness/bin/Dictator.app /Applications/              
open /Applications/Dictator.app                                        
