load("render.star", "render")
load("time.star", "time")
load("http.star", "http")
load("encoding/json.star", "json")
load("schema.star", "schema")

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

    # Get current time
    now = time.now().in_location(timezone)
    time_str = now.format("3:04 PM")

    # Fetch weather data from Open-Meteo
    weather_url = "https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m&temperature_unit=celsius" % (loc["lat"], loc["lng"])

    weather_resp = http.get(weather_url, ttl_seconds = 600)

    if weather_resp.status_code != 200:
        temp_str = "--°C"
    else:
        weather_data = weather_resp.json()
        temp = int(weather_data["current"]["temperature_2m"])
        temp_str = "%d°C" % temp

    return render.Root(
        child = render.Box(
            child = render.Column(
                expanded = True,
                main_align = "space_between",
                children = [
                    # Top spacer
                    render.Box(height = 8),
                    # Time in the middle
                    render.Row(
                        expanded = True,
                        main_align = "center",
                        children = [
                            render.Text(
                                content = time_str,
                                font = "6x13",
                            ),
                        ],
                    ),
                    # Weather in bottom right
                    render.Row(
                        expanded = True,
                        main_align = "end",
                        children = [
                            render.Text(
                                content = temp_str,
                                font = "tom-thumb",
                            ),
                        ],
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
