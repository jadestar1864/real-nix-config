/*
Settings for running an SSH server.
*/
{
  services.openssh = {
    enable = true;

    allowSFTP = true;
    openFirewall = true; # opens the SSH port in the system firewall

    settings = {
      /*
      I use a very restrictive algorithm selection, mostly taken from:
      https://blog.stribik.technology/2015/01/04/secure-secure-shell.html
      */
      KexAlgorithms = [
        "sntrup761x25519-sha512@openssh.com" # new post-quantum kex
        "curve25519-sha256@libssh.org"
      ];
      Ciphers = [
        "chacha20-poly1305@openssh.com"
        "aes256-gcm@openssh.com"
        "aes128-gcm@openssh.com"
        "aes256-ctr"
        "aes192-ctr"
        "aes128-ctr"
      ];
      /*
      - initially, I only used the `*-etm` options here
      - the general opinion seems to be that EtM, encrypt-then-MAC is most secure
      - however, there seems to have been attack on these
      - see:
        - https://security.stackexchange.com/a/276411
        - https://mstdn.social/@jschauma/111613556511550132
      - should be fine, is patched and need specific circumstances
      - still, it's a reason to keep the non -etm algos in as well
      - also because not all clients have -etm support, e.g. GitJournal
      */
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "hmac-sha2-512"
        "hmac-sha2-256"
        "umac-128-etm@openssh.com"
      ];

      /*
      The `-cert-v01` algos are *actually* CA-like certificate stuff:
      https://superuser.com/questions/1225440/whats-the-purpose-of-ssh-ed25519-cert-v01

      The `sk-` algos correspond to `-sk` keys used with security keys with U2F/FIDO:
      https://security.stackexchange.com/questions/240991/what-is-the-sk-ending-for-ssh-key-types
      */
      HostKeyAlgorithms = "ssh-ed25519,ssh-ed25519-cert-v01@openssh.com";
      PubkeyAcceptedAlgorithms = "ssh-ed25519,ssh-ed25519-cert-v01@openssh.com,sk-ssh-ed25519@openssh.com,sk-ssh-ed25519-cert-v01@openssh.com,ssh-rsa,ssh-rsa-cert-v01@openssh.com";

      # allow no root login and only pubkey auth
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false; # previously known as ChallengeResponseAuthentication
    };

    /*
    By default `authorizedKeysFiles` is merged with some default options so it always includes the
    homedirs of users. However, we want to specify all authorized keys declaratively from this
    config, so we disable this.

    This means that the normal `~/.ssh/authorized_keys` files in the user dirs are ignored!
    */
    authorizedKeysInHomedir = false;

    /*
    Note: for agenix any machine using this config needs an SSH host key regardless of whether sshd
    is used or not.

    Host key generation only happens when the sshd service is started, so an ed25519 host key has to
    be created manually during installation.
    */
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
  };
}
