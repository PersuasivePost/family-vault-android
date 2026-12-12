# Family Vault (Android)

A private family's build of the open source Bitwarden® Password Manager for Android, pointed at
the family's own Vaultwarden server.

**This is not a Bitwarden product.** It is not made, endorsed or supported by Bitwarden, Inc.
"Bitwarden" is a trademark of Bitwarden, Inc. If you are not in this family, use the
[official app](https://github.com/bitwarden/android).

- Code: GPLv3, like the original ([LICENSE.txt](../LICENSE.txt)); all credit to the upstream authors.
- The `family` branch is an upstream release tag plus a few commits. `main` mirrors upstream.
- What differs: app name, icon, application ID and the default server. Encryption, sync, autofill
  and login code are unmodified. See `git diff <upstream tag>..family`, and `family/rebrand.py`
  for the text replaced at build time.
- Original README: [README.md](../README.md)
