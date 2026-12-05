#!/bin/bash
# set -e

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
# Author: J. (qwertyc)
# Co-Author: Alberto Antonio Rebonatto Neto (BetoNetu)
#
# You should have received a copy of the GNU Lesser General Public License along with QualCoder.
# If not, see <https://www.gnu.org/licenses/>.
#
# https://github.com/ccbogel/QualCoder
# https://qualcoder-org.github.io
# https://qualcoder.wordpress.com/
# https://qualcoder.org/

VERSION="$1"

if [ -z "$VERSION" ]; then
    echo "Usage: $0 <version> (ex: 4.0)"
    exit 1
fi

srcdir="QualCoder-$VERSION"

NEW_DIR="qualcoder-${VERSION}"

# Compile
if [ -d "$srcdir"/dist ]; then
    echo "Binary exist"
else
    echo "Compile QualCoder"
    # Compile QualCoder
    python3 -m venv "$srcdir/.venv"
    source "$srcdir"/.venv/bin/activate
    python -m pip install --upgrade pip
    pip install -r "$srcdir"/requirements.txt
    pyinstaller "$srcdir"/qualcoder.spec
    deactivate
fi

# Setup
echo "Copy template ${NEW_DIR}..."
cp -r debian-template/* "$NEW_DIR"

mkdir -p "${NEW_DIR}/opt/qualcoder"
cp -r "$srcdir/dist/QualCoder" "${NEW_DIR}/opt/qualcoder"

mkdir -p "${NEW_DIR}/usr/bin/"
cat >"${NEW_DIR}/usr/bin/qualcoder" <<WRAP
#!/bin/sh

# /usr/bin/qualcoder - A wrapper for the --one-dir
# pyinstaller binary
# ---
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
# You should have received a copy of the GNU Lesser General Public License along with QualCoder.
# If not, see <https://www.gnu.org/licenses/>.
# 
# Author: J. (qwertyc)
# Co-author: Alberto Antonio Rebonatto Neto (BetoNetu)
#
# https://github.com/ccbogel/QualCoder
# https://qualcoder-org.github.io
# https://qualcoder.wordpress.com/
# https://qualcoder.org/

cd /opt/qualcoder/|| exit 1
exec ./QualCoder "\$@"
WRAP
chmod +x "${NEW_DIR}/usr/bin/qualcoder"

# Changelog
echo "Update changelog ..."
cat > "${NEW_DIR}/debian/changelog" << EOF
qualcoder (${VERSION}) UNRELEASED; urgency=medium

  * New upstream release ${VERSION}.
  * See https://github.com/ccbogel/QualCoder/releases/tag/${VERSION}

 -- QualCoder Team <contact@qualcoder.org>  $(date -R)
EOF

sed -i "s/Standards-Version:.*/Standards-Version: ${VERSION}/" "${NEW_DIR}/debian/control"

#  Create .deb
echo "Build version ${VERSION}..."
cd "$NEW_DIR"
debuild -us -uc
cd ..
lintian qualcoder_${VERSION}_amd64.deb

echo "Package released : qualcoder_${VERSION}_amd64.deb"
