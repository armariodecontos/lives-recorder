import logging
import re

from streamlink.plugin import Plugin, pluginmatcher
from streamlink.stream.hls import HLSStream

log = logging.getLogger(__name__)

STREAM_INFO = "https://www.cam4.com/rest/v1.0/profile/{0}/streamInfo"
INFO_URL = "https://www.cam4.com/rest/v1.0/search/performer/{0}"


@pluginmatcher(re.compile(
    r"https?://(?:\w+\.)?cam4\.com/(?P<username>\w+)"
))
class Cam4(Plugin):
    def _get_streams(self):
        username = self.match["username"]

        res = self.session.http.get(INFO_URL.format(username))
        data = self.session.http.json(res)

        online = data.get("online")
        log.info(f"Stream status: {'online' if online else 'offline'}")
        if not online:
            return

        res = self.session.http.get(STREAM_INFO.format(username))
        data = self.session.http.json(res)

        if data.get("canUseCDN") and data.get("cdnURL"):
            url = data["cdnURL"]
            log.debug(f"Playlist URL: {url}")
            return HLSStream.parse_variant_playlist(self.session, url)

        log.info("Access: private")


__plugin__ = Cam4
