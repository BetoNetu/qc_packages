#!/usr/bin/env bash

# Maintainer: BetoNetu <beto.rebonatto.neto@gmail.com>

# ---
#
# This file is part of QualCoder.
#
# QualCoder is free software: you can redistribute it and/or modify it under the
# terms of the GNU Lesser General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later version.
#
# QualCoder is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
# without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# Author Alberto Antonio Rebonatto Neto (BetoNetu)
#
# You should have received a copy of the GNU Lesser General Public License along with QualCoder.
# If not, see <https://www.gnu.org/licenses/>.
#
# https://github.com/ccbogel/QualCoder
# https://qualcoder-org.github.io
# https://qualcoder.wordpress.com/
# https://qualcoder.org/

set -euo pipefail

building(){
  updpkgsums
  makepkg -s
}

# Initialize build environment
cd arch
sudo pacman -Syu --noconfirm --needed base-devel git pacman-contrib
less --use-color PKGBUILD
echo "Starting QualCoder build"

status=0

if ! building; then
  status=$?
  exit "$status"
fi

echo "Done"
exit "$status"
