{
    config,
        lib,
        pkgs,
        modulesPath,
        media_mount_subfolder,
        home_dir,
        uid,
        gid,
        ...
}:
{
    age = {
        secrets.media-password = {
            file = ../secrets/media-password.age;
            path = "/etc/cifs-credentials/media-share";
        };
        identityPaths = [
            "${home_dir}/.ssh/id_ed25519"
        ];
    };

    fileSystems = {
        "/media/share" = {
            device = "//192.168.1.11/jack/${media_mount_subfolder}";
            fsType = "cifs";
            options = [
                "credentials=/etc/cifs-credentials/media-share"
                    "uid=${uid}"
                    "gid=${gid}"
                    "file_mode=0777"
                    "dir_mode=0777"
                    "noperm"
                    "nounix"
                    "x-systemd.automount"
            ];
        };
    };
}
