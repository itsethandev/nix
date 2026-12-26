# File sharing

`modules.nixos.file-sharing` enables an authenticated, writable Samba share named `public`. Guest access, NetBIOS, and winbind are disabled; firewall ports stay closed.

1. Set `fileSharing.user` to an existing local account.
2. Provision Samba credentials for that account.
3. To share a different directory, set `services.samba.settings.public.path`. The default is the user's `Public` directory, created with mode `0750`.
