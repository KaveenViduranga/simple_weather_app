class IconMapper {
  static String getWeatherIconAsset(String iconCode) {
    // A mapping from OpenWeatherMap icon codes to your local asset paths.
    // You will need to ensure these files exist in assets/icons/
    switch (iconCode) {
      case '01d':
        return 'assets/icons/clear_sky_day.png';
      case '01n':
        return 'assets/icons/clear_sky_night.png';
      case '02d':
        return 'assets/icons/few_clouds_day.png';
      case '02n':
        return 'assets/icons/few_clouds_night.png';
      case '03d':
      case '03n':
        return 'assets/icons/scattered_clouds.png';
      case '04d':
      case '04n':
        return 'assets/icons/broken_clouds.png';
      case '09d':
      case '09n':
        return 'assets/icons/shower_rain.png';
      case '10d':
        return 'assets/icons/rain_day.png';
      case '10n':
        return 'assets/icons/rain_night.png';
      case '11d':
      case '11n':
        return 'assets/icons/thunderstorm.png';
      case '13d':
      case '13n':
        return 'assets/icons/snow.png';
      case '50d':
      case '50n':
        return 'assets/icons/mist.png';
      default:
        return 'assets/icons/default.png'; // A default icon for unhandled cases
    }
  }
}
