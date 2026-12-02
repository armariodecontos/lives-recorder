import logging
import re
import uuid

from streamlink.plugin import Plugin, pluginmatcher
from streamlink.stream.hls import HLSStream

log = logging.getLogger(__name__)

API_HLS = "https://chaturbate.com/get_edge_hls_url_ajax/"


@pluginmatcher(re.compile(
    r"https?://(?:\w+\.)?chaturbate\.com/(?P<username>\w+)"
))
class Chaturbate(Plugin):
    def _get_streams(self):
        username = self.match["username"]
        token = uuid.uuid4().hex.upper()[:32]

        headers = {
            "Content-Type": "application/x-www-form-urlencoded",
            "X-CSRFToken": token,
            "X-Requested-With": "XMLHttpRequest",
            "Referer": self.url,
        }
        cookies = {"csrftoken": token}
        data = {"room_slug": username, "bandwidth": "high"}

        res = self.session.http.post(API_HLS, headers=headers, cookies=cookies, data=data)
        info = self.session.http.json(res)

        status = info.get("room_status")
        url = info.get("url")
        log.info(f"Stream status: {status}")
        log.debug(f"Playlist URL: {url}")

        if info.get("success") and status == "public" and url:
            return HLSStream.parse_variant_playlist(self.session, url)


__plugin__ = Chaturbate
