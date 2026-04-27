import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'weather_model.dart';
import 'weather_service.dart';
import 'weather_animations.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  final WeatherService _service = WeatherService();
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  WeatherModel? _weather;
  bool _loading = false;
  String? _error;
  bool _searchVisible = false;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadDefault();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadDefault() async {
    await _fetchWeather('Jakarta');
  }

  Future<void> _fetchWeather(String city) async {
    if (city.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    _fadeCtrl.reset();
    try {
      final data = await _service.getWeatherByCity(city.trim());
      setState(() {
        _weather = data;
        _loading = false;
        _searchVisible = false;
      });
      _fadeCtrl.forward();
      _searchCtrl.clear();
      _focusNode.unfocus();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  WeatherCondition _getCondition() {
    if (_weather == null) return WeatherCondition.clearDay;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return getWeatherCondition(
      _weather!.weatherId,
      now,
      _weather!.sunrise,
      _weather!.sunset,
    );
  }

  List<Color> _getGradient() {
    return getGradientColors(_getCondition());
  }

  String _conditionLabel() {
    if (_weather == null) return '';
    final condition = _getCondition();
    switch (condition) {
      case WeatherCondition.thunderstorm: return 'Badai Petir';
      case WeatherCondition.rain: return 'Hujan';
      case WeatherCondition.drizzle: return 'Gerimis';
      case WeatherCondition.snow: return 'Salju';
      case WeatherCondition.atmosphere: return 'Kabut';
      case WeatherCondition.clearDay: return 'Cerah';
      case WeatherCondition.clearNight: return 'Malam Cerah';
      case WeatherCondition.cloudyPartly: return 'Berawan Sebagian';
      case WeatherCondition.cloudyMostly: return 'Mendung';
    }
  }

  String _getWeatherEmoji() {
    if (_weather == null) return '🌤';
    final condition = _getCondition();
    switch (condition) {
      case WeatherCondition.thunderstorm: return '⛈';
      case WeatherCondition.rain: return '🌧';
      case WeatherCondition.drizzle: return '🌦';
      case WeatherCondition.snow: return '❄️';
      case WeatherCondition.atmosphere: return '🌫';
      case WeatherCondition.clearDay: return '☀️';
      case WeatherCondition.clearNight: return '🌙';
      case WeatherCondition.cloudyPartly: return '⛅';
      case WeatherCondition.cloudyMostly: return '☁️';
    }
  }

  bool _isLight() {
    final cond = _getCondition();
    return cond == WeatherCondition.snow ||
        cond == WeatherCondition.clearDay ||
        cond == WeatherCondition.cloudyPartly;
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _getGradient();
    final textColor = _isLight() ? const Color(0xFF1a2a3a) : Colors.white;
    final subColor = _isLight()
        ? const Color(0xFF1a2a3a).withOpacity(0.7)
        : Colors.white.withOpacity(0.75);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // BACKGROUND ANIMATION
              Positioned.fill(
                child: WeatherAnimationWidget(condition: _getCondition()),
              ),

              // MAIN CONTENT
              Column(
                children: [
                  _buildTopBar(textColor, subColor),
                  Expanded(
                    child: _loading
                        ? _buildLoading(textColor)
                        : _error != null
                            ? _buildError(textColor)
                            : _weather != null
                                ? _buildWeatherContent(textColor, subColor)
                                : const SizedBox(),
                  ),
                ],
              ),

              // SEARCH OVERLAY
              if (_searchVisible)
                _buildSearchOverlay(textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(Color textColor, Color subColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Langit',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: textColor,
                letterSpacing: 2,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _searchVisible = true),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                ),
              ),
              child: Icon(Icons.search_rounded, color: textColor, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(Color textColor, Color subColor) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // Location
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_rounded,
                      color: textColor.withOpacity(0.8), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${_weather!.cityName}, ${_weather!.country}',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Condition
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.25)),
                ),
                child: Text(
                  '${_getWeatherEmoji()}  ${_conditionLabel()}',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // HUGE TEMPERATURE
              Text(
                '${_weather!.temperature.round()}°',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 110,
                  fontWeight: FontWeight.w300,
                  color: textColor,
                  height: 1,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _weather!.description.toUpperCase(),
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: subColor,
                  letterSpacing: 3,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Terasa seperti ${_weather!.feelsLike.round()}°C',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: subColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '↑ ${_weather!.tempMax.round()}°   ↓ ${_weather!.tempMin.round()}°',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: subColor,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 36),

              // STATS CARDS
              _buildStatsRow(textColor, subColor),

              const SizedBox(height: 16),

              _buildSecondStatsRow(textColor, subColor),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(Color textColor, Color subColor) {
    return Row(
      children: [
        _buildStatCard(
          icon: Icons.water_drop_rounded,
          label: 'Kelembaban',
          value: '${_weather!.humidity}%',
          textColor: textColor,
          subColor: subColor,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          icon: Icons.air_rounded,
          label: 'Angin',
          value: '${_weather!.windSpeed.toStringAsFixed(1)} m/s',
          textColor: textColor,
          subColor: subColor,
        ),
      ],
    );
  }

  Widget _buildSecondStatsRow(Color textColor, Color subColor) {
    return Row(
      children: [
        _buildStatCard(
          icon: Icons.visibility_rounded,
          label: 'Visibilitas',
          value: '${(_weather!.visibility / 1000).toStringAsFixed(1)} km',
          textColor: textColor,
          subColor: subColor,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          icon: Icons.compress_rounded,
          label: 'Tekanan',
          value: '${_weather!.pressure} hPa',
          textColor: textColor,
          subColor: subColor,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color textColor,
    required Color subColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: textColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: subColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchOverlay(Color textColor) {
    return GestureDetector(
      onTap: () {
        setState(() => _searchVisible = false);
        _focusNode.unfocus();
      },
      child: Container(
        color: Colors.black54,
        child: SafeArea(
          child: GestureDetector(
            onTap: () {}, // prevent dismiss inside
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 20,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              color: Colors.grey, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              focusNode: _focusNode,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onSubmitted: _fetchWeather,
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cari kota...',
                                hintStyle: GoogleFonts.outfit(
                                  color: Colors.grey,
                                  fontSize: 15,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _fetchWeather(_searchCtrl.text),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF38a0e8),
                                    Color(0xFF1a6fc4),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Cari',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.red.shade400, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: GoogleFonts.outfit(
                                  color: Colors.red.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // quick city suggestions
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'Jakarta',
                        'Surabaya',
                        'Bandung',
                        'Bali',
                        'Yogyakarta',
                        'Medan',
                        'Tokyo',
                        'London',
                        'New York',
                      ]
                          .map(
                            (city) => GestureDetector(
                              onTap: () => _fetchWeather(city),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 6,
                                    )
                                  ],
                                ),
                                child: Text(
                                  city,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1a6fc4),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(textColor),
              strokeWidth: 2.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Memuat cuaca...',
            style: GoogleFonts.outfit(color: textColor, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Color textColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, color: textColor, size: 64),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(color: textColor, fontSize: 16),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _loadDefault,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Text(
                  'Coba Lagi',
                  style: GoogleFonts.outfit(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
