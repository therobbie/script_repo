#/bin/zsh
# Author: Robert Henderson
# Date: 05-30-2026
#
# Description:
#   Automate virtual machine setup for testing IT development work.
#
# Goals:
#   Setup environment
#       - Utility install
#           - Installomator
#       - App Installs via appList variable
#       - Setup Dock
#

## Variables ##

# appList holds list of installomator labels to install associated applications. Modify this variable to install apps you would like
appList=("dialog" "dockutil" "microsoftvisualstudiocode" "sloth" "jamfpppcutility")

# Grab currently logged in user
localUserName="$(stat -f '%Su' /dev/console)"

# Computer Name
computerName="vmtest"

## MAIN SCRIPT ##

# Check if the script is running with root privileges
if [[ $EUID -ne 0 ]]; then
    echo "Privileges are not elevated. Requesting authentication..."
    # Re-execute the script using sudo, passing all original arguments
    exec sudo "$0" "$@"
fi

# Download and install installomator script, latest release
curl -L -o /usr/local/bin/Installomator.sh "https://github.com/Installomator/Installomator/raw/refs/heads/main/Installomator.sh"

# Verify download was successful, if not stop here
if [ ! -f /usr/local/bin/Installomator.sh ]; then
    # Not found, exit out
    echo "Installomator was not found in usr local bin. Stopping script"
    exit 1
else
    # Set permissions on Installomator since downloaded without execute bit
    chmod 775 /usr/local/bin/Installomator.sh

    # Enable prod mode in installomator script
    sed -i '' 's/DEBUG=1/DEBUG=0/g' /usr/local/bin/Installomator.sh
fi


### Download and install utilities and apps listed above

for app in "${appList[@]}"; do
    # Loop through app list variable and install each desired application
    /usr/local/bin/Installomator.sh "${app}"
done

### Setup dock

# Setup Dock for use. Clean all apps from the dock.
/usr/local/bin/dockutil --remove all --allhomes --no-restart

# Setup some Defaults
# Added if statement to handle differences between Tahoe and older macOSes
if [ -d /Applications/Launchpad.app ]; then
    /usr/local/bin/dockutil --add "/Applications/Launchpad.app" --allhomes --no-restart
fi


# Modify this block to fit how you want your docked layed out
/usr/local/bin/dockutil --add '/Applications' --position beginning --view list --display folder --sort name --allhomes --no-restart
/usr/local/bin/dockutil --add "/Applications/Safari.app" --position end --allhomes --no-restart  
/usr/local/bin/dockutil --add "/Applications/Visual Studio Code.app" --position end --allhomes --no-restart 
/usr/local/bin/dockutil --add "/Applications/Sloth.app" --position end --allhomes --no-restart
/usr/local/bin/dockutil --add "/Applications/PPPC Utility.app" --position end --allhomes --no-restart
/usr/local/bin/dockutil --add "/Applications/Utilities/Terminal.app" --position end --allhomes --no-restart 

killall Dock


## Set computer name

# Set the computer's name to the value set above
/usr/sbin/scutil --set HostName "${computerName}"
/usr/sbin/scutil --set LocalHostName "${computerName}"
/usr/sbin/scutil --set ComputerName "${computerName}"
dscacheutil -flushcache

echo "Computer name set to: ${computerName}"


## Set HD drive name to computer name

# Grab current boot drive mount
echo "Getting current boot drive device"
volMount=`bless --getBoot`
echo "Boot drive: ${volMount}"

# Output plist with information on this volume
diskutil info -plist ${volMount} > /tmp/driveinfo.plist

curDriveName=`defaults read /tmp/driveinfo VolumeName`
echo "${volMount} mounted on ${curDriveName}"

driveName="${computerName} HD"


driveName=`echo ${driveName} | tr '[:lower:]' '[:upper:]'`

echo "Boot Drive Name: ${driveName}"

# Set hard drive name
echo "Setting drive name..."
if [ -d "/Volumes/${curDriveName}" ]; then
    diskutil rename "/Volumes/${curDriveName}" "${driveName}"

else
	echo "No drive found at path: ${curDriveName}"
fi

echo "Default setup of virtual machine complete"

exit 0            
