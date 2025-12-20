load("render.star", "render")
load("time.star", "time")
load("http.star", "http")
load("encoding/json.star", "json")
load("schema.star", "schema")

# Load weather icons from images folder
load("images/sunny.png", SUNNY_FILE = "file")
load("images/sunnyish.png", SUNNYISH_FILE = "file")
load("images/moony.png", MOONY_FILE = "file")
load("images/moonyish.png", MOONYISH_FILE = "file")
load("images/cloudy.png", CLOUDY_FILE = "file")
load("images/rainy.png", RAINY_FILE = "file")
load("images/snowy.png", SNOWY_FILE = "file")
load("images/thundery.png", THUNDERY_FILE = "file")
load("images/foggy.png", FOGGY_FILE = "file")
load("images/calendar.png", CALENDAR_FILE = "file")

# Read icon data
SUN_ICON = SUNNY_FILE.readall()
SUNNYISH_ICON = SUNNYISH_FILE.readall()
MOON_ICON = MOONY_FILE.readall()
MOONYISH_ICON = MOONYISH_FILE.readall()
CLOUD_ICON = CLOUDY_FILE.readall()
RAIN_ICON = RAINY_FILE.readall()
SNOW_ICON = SNOWY_FILE.readall()
THUNDER_ICON = THUNDERY_FILE.readall()
FOG_ICON = FOGGY_FILE.readall()
CALENDAR_ICON = CALENDAR_FILE.readall()

def get_weather_icon(weather_code, is_day):
    """Return appropriate icon based on WMO weather code and time of day."""
    # WMO Weather interpretation codes (WW)
    # 0: Clear sky
    # 1, 2, 3: Mainly clear, partly cloudy, overcast
    # 45, 48: Fog
    # 51, 53, 55: Drizzle
    # 61, 63, 65: Rain
    # 66, 67: Freezing rain
    # 71, 73, 75: Snow fall
    # 77: Snow grains
    # 80, 81, 82: Rain showers
    # 85, 86: Snow showers
    # 95, 96, 99: Thunderstorm

    if weather_code == 0:
        # Clear sky
        return SUN_ICON if is_day else MOON_ICON
    elif weather_code == 1:
        # Mainly clear
        return SUNNYISH_ICON if is_day else MOONYISH_ICON
    elif weather_code in [2, 3]:
        # Partly cloudy / Overcast
        return CLOUD_ICON
    elif weather_code in [45, 48]:
        return FOG_ICON
    elif weather_code in [51, 53, 55, 61, 63, 65, 66, 67, 80, 81, 82]:
        return RAIN_ICON
    elif weather_code in [71, 73, 75, 77, 85, 86]:
        return SNOW_ICON
    elif weather_code in [95, 96, 99]:
        return THUNDER_ICON
    else:
        return CLOUD_ICON

def get_weather_emoji(weather_code, is_day):
    """Return appropriate emoji based on WMO weather code and time of day."""
    if weather_code == 0:
        # Clear sky
        return "☀️" if is_day else "🌙"
    elif weather_code == 1:
        # Mainly clear
        return "🌤️" if is_day else "🌙"
    elif weather_code in [2, 3]:
        # Partly cloudy / Overcast
        return "☁️"
    elif weather_code in [45, 48]:
        return "🌫️"
    elif weather_code in [51, 53, 55, 61, 63, 65, 66, 67, 80, 81, 82]:
        return "🌧️"
    elif weather_code in [71, 73, 75, 77, 85, 86]:
        return "❄️"
    elif weather_code in [95, 96, 99]:
        return "⛈️"
    else:
        return "☁️"

DEFAULT_LOCATION = """
{
    "lat": 25.2048,
    "lng": 55.2708,
    "description": "Dubai, UAE"
}
"""

DEFAULT_TIMEZONE = "Asia/Dubai"

def main(config):
    location = config.get("location", DEFAULT_LOCATION)
    loc = json.decode(location)
    timezone = config.get("timezone", DEFAULT_TIMEZONE)

    # Get current time and date
    now = time.now().in_location(timezone)
    time_str = now.format("15:04")
    date_str = now.format("Jan 2")

    # Fetch weather data from Open-Meteo (including weather code and is_day)
    weather_url = "https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m,weather_code,is_day&temperature_unit=celsius" % (loc["lat"], loc["lng"])

    weather_resp = http.get(weather_url, ttl_seconds = 600)

    if weather_resp.status_code != 200:
        temp_str = "--°C"
        weather_emoji = "☁️"
    else:
        weather_data = weather_resp.json()
        temp = int(weather_data["current"]["temperature_2m"])
        temp_str = "%d°C" % temp
        weather_code = int(weather_data["current"]["weather_code"])
        is_day = weather_data["current"]["is_day"] == 1
        weather_emoji = get_weather_emoji(weather_code, is_day)

    # Each row height = 32 / 3 ≈ 10 pixels
    row_height = 10

    return render.Root(
        child = render.Padding(
            pad = (2, 1, 2, 1),  # left, top, right, bottom
            child = render.Column(
                expanded = True,
                children = [
                    # Row 1: Calendar icon and date
                    render.Box(
                        height = row_height,
                        child = render.Row(
                            expanded = True,
                            main_align = "start",
                            cross_align = "center",
                            children = [
                                render.Image(src = CALENDAR_ICON, height = 8),
                                render.Box(width = 3),
                                render.Text(
                                    content = date_str,
                                    font = "tb-8",
                                ),
                            ],
                        ),
                    ),
                    # Row 2: Clock emoji and time
                    render.Box(
                        height = row_height,
                        child = render.Row(
                            expanded = True,
                            main_align = "start",
                            cross_align = "center",
                            children = [
                                render.Emoji(emoji = "🕐", height = 10),
                                render.Box(width = 3),
                                render.Text(
                                    content = time_str,
                                    font = "tb-8",
                                ),
                            ],
                        ),
                    ),
                    # Row 3: Weather emoji and temperature
                    render.Box(
                        height = row_height,
                        child = render.Row(
                            expanded = True,
                            main_align = "start",
                            cross_align = "center",
                            children = [
                                render.Emoji(emoji = weather_emoji, height = 10),
                                render.Box(width = 3),
                                render.Text(
                                    content = temp_str,
                                    font = "tb-8",
                                ),
                            ],
                        ),
                    ),
                ],
            ),
        ),
    )

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Location(
                id = "location",
                name = "Location",
                desc = "Location for weather",
                icon = "locationDot",
            ),
            schema.Text(
                id = "timezone",
                name = "Timezone",
                desc = "Timezone for time display",
                icon = "clock",
                default = DEFAULT_TIMEZONE,
            ),
        ],
    )
