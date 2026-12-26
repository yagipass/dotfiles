{ caddy }:

caddy.withPlugins {
  plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
  hash = "sha256-i43rOra4tvTQJzl9Zw+yQTLYwt37XxJWzsU9YG9Jev8=";
}
