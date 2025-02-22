import phonenumbers


def normalize_phone_number(num: str) -> str:
    try:
        return phonenumbers.format_number(
            phonenumbers.parse(num, "US"), phonenumbers.PhoneNumberFormat.E164
        )
    except phonenumbers.NumberParseException:
        return num
