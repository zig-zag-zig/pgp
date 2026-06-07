# pgp

Small interactive GPG helper for encrypting, decrypting, importing, exporting, and deleting keys.

## Install

```bash
git clone https://github.com/zig-zag-zig/pgp.git
cd pgp
./install.sh
```

The installer skips already-installed dependencies. If `gpg` is missing, it asks before installing the missing package with `apt-get`; answering no cancels installation.

## Run

```bash
pgp
```

From a clone without installing:

```bash
./bin/pgp
```

## Notes

This script uses your normal GnuPG keyring. Review prompts carefully before exporting or deleting private keys.

## License

MIT
