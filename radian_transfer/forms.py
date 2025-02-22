import hashlib
from typing import Optional

import requests
from wtforms import ValidationError

from radian_transfer.log import log_error


class NotPwned:
    def __init__(self, message=None):
        self.message = message

    def __call__(self, form, field):
        h = hashlib.sha1(field.data.encode()).hexdigest()
        try:
            resp = requests.get(
                f"https://api.pwnedpasswords.com/range/{h[:5]}", timeout=5
            )
            resp.raise_for_status()
        except Exception as e:
            log_error("HIBP check", e)
            return  # don't block account creation on this
        for line in resp.text.splitlines():
            if line[:35] == h[5:]:
                num_breaches = int(line[36:])
                message = field.ngettext(
                    "Password has appeared in a data breach already.",
                    "Password has appeared in %(num_breaches)d data breaches already.",
                    num_breaches,
                )
                raise ValidationError(
                    message % dict(num_breaches=num_breaches),
                )


def strip_safe(s: Optional[str]) -> Optional[str]:
    if s is None:
        return None
    return s.strip()
