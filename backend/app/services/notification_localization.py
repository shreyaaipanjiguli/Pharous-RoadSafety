HAZARD_LABELS = {
    "en": {
        "landslide": "Landslide",
        "falling_rock": "Falling rock",
        "blockage": "Road blockage",
    },
    "hi": {
        "landslide": "भूस्खलन",
        "falling_rock": "गिरती चट्टान",
        "blockage": "सड़क अवरोध",
    },
    "kn": {
        "landslide": "ಭೂಕುಸಿತ",
        "falling_rock": "ಬೀಳುವ ಬಂಡೆ",
        "blockage": "ರಸ್ತೆ ತಡೆ",
    },
}

RISK_LABELS = {
    "en": {"Green": "Green", "Yellow": "Yellow", "Orange": "Orange", "Red": "Red"},
    "hi": {"Green": "हरा", "Yellow": "पीला", "Orange": "नारंगी", "Red": "लाल"},
    "kn": {"Green": "ಹಸಿರು", "Yellow": "ಹಳದಿ", "Orange": "ಕಿತ್ತಳೆ", "Red": "ಕೆಂಪು"},
}


def supported_language(language: str | None) -> str:
    return language if language in {"en", "hi", "kn"} else "en"


def hazard_notification_text(
    language: str | None,
    hazard_type: str,
) -> tuple[str, str]:
    language = supported_language(language)
    hazard_key = hazard_type.strip().lower().replace(" ", "_")
    label = HAZARD_LABELS[language].get(hazard_key)

    if label is None:
        label = {
            "en": "Other hazard",
            "hi": "अन्य खतरा",
            "kn": "ಇತರ ಅಪಾಯ",
        }[language]

    if language == "hi":
        return (
            "आगे खतरा है",
            f"आपके आगे के मार्ग पर 500 मीटर के भीतर {label} की सूचना मिली है। कृपया सावधानी से आगे बढ़ें।",
        )
    if language == "kn":
        return (
            "ಮುಂದೆ ಅಪಾಯವಿದೆ",
            f"ನಿಮ್ಮ ಮುಂದಿನ ಮಾರ್ಗದ 500 ಮೀಟರ್ ಒಳಗೆ {label} ವರದಿಯಾಗಿದೆ. ದಯವಿಟ್ಟು ಎಚ್ಚರಿಕೆಯಿಂದ ಸಾಗಿರಿ.",
        )
    return (
        "Hazard ahead",
        f"{label} reported within 500 metres of your upcoming route. Please proceed carefully.",
    )


def risk_notification_text(
    language: str | None,
    previous_level: str,
    current_level: str,
) -> tuple[str, str]:
    language = supported_language(language)
    labels = RISK_LABELS[language]
    previous = labels.get(previous_level, previous_level)
    current = labels.get(current_level, current_level)

    if language == "hi":
        return (
            f"मार्ग का जोखिम बढ़कर {current} हो गया",
            f"आपके चुने हुए मार्ग का जोखिम {previous} से बढ़कर {current} हो गया है। कृपया सावधानी से आगे बढ़ें।",
        )
    if language == "kn":
        return (
            f"ಮಾರ್ಗದ ಅಪಾಯ {current} ಮಟ್ಟಕ್ಕೆ ಏರಿದೆ",
            f"ನೀವು ಆಯ್ಕೆ ಮಾಡಿದ ಮಾರ್ಗದ ಅಪಾಯ {previous} ರಿಂದ {current} ಕ್ಕೆ ಏರಿದೆ. ದಯವಿಟ್ಟು ಎಚ್ಚರಿಕೆಯಿಂದ ಸಾಗಿರಿ.",
        )
    return (
        f"Route risk increased to {current}",
        f"Risk on your selected route has increased from {previous} to {current}. Please proceed carefully.",
    )


def localize_legacy_hazard_notification(notification, language: str):
    """Translate existing English hazard inbox rows for API display only."""
    if notification.type != "hazard" or notification.title != "Hazard ahead":
        return notification.title, notification.body

    marker = " reported within 500 metres"
    if marker not in notification.body:
        return notification.title, notification.body

    hazard_type = notification.body.split(marker, 1)[0].strip()
    return hazard_notification_text(language, hazard_type)
