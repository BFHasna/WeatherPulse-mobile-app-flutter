import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main(){
  runApp(MyApp());
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final TextEditingController _cityController = TextEditingController();
  String weatherText = "Search a city name to find weather details";
  bool isLoading = false;

  String? errorMessage;
  String? cityName;
  String? countryName;
  double? temperature;
  double? windSpeed;
  int? weatherCode;

  IconData _weatherIcon(int? code){
    if(code==null){
      return Icons.cloud_queue;
    }
    if (code == 0){
      return Icons.wb_sunny;
    }
    if (code == 1 || code == 2){
      return Icons.cloud_queue;
    }
    if (code == 3){
      return Icons.cloud;
    }
    if (code == 45 || code == 48){
      return Icons.foggy;
    }
    if (code >= 51 && code <= 67){
      return Icons.grain;
    }
    if (code >= 71 && code <= 77){
      return Icons.ac_unit;
    }
    if (code >= 80 && code <= 82){
      return Icons.umbrella;
    }
    if (code >= 95){
      return Icons.thunderstorm;
    }
    return Icons.cloud;
  }

  String _weatherLabel(int? code){
    if (code == null){
      return 'Unknown';
    }
    if (code == 0){
      return 'Clear Sky';
    }
    if (code == 1 || code == 2) {
      return 'Partly Cloudy';
    }
    if (code == 3){
      return 'Overcast';
    }
    if (code == 45 || code == 48){
      return 'Foggy';
    }
    if (code >= 51 && code <= 67){
      return 'Rain / Drizzle';
    }
    if (code >= 71 && code <= 77){
      return 'Snow';
    }
    if (code >= 80 && code <= 82){
      return 'Showers';
    }
    if (code >= 95){
      return 'Thunderstorm';
    }
    return 'Cloudy';
  }

  Future<void> fetchWeatherByCity(String cityName) async{
    final trimmedCity = cityName.trim();
    if(trimmedCity.isEmpty){
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage=null;
    });

    try{
      final geoUrl = Uri.parse(
        'https://geocoding-api.open-meteo.com/v1/search'
        '?name=${Uri.encodeComponent(trimmedCity)}&count=1',
      );
      final geoResponse = await http
        .get(geoUrl)
        .timeout(Duration(seconds: 10));
      
      if(geoResponse.statusCode !=200){
        if(!mounted){
          return;
        }
        setState(() {
          errorMessage="City search error: ${geoResponse.statusCode}";
        });
        return;
      }

      final geoData = jsonDecode(geoResponse.body) as Map<String, dynamic>;
      final results = geoData['results'] as List<dynamic>?;

      if(results==null||results.isEmpty){
        if(!mounted){
          return;
        }
        setState((){
          errorMessage="City $trimmedCity not found";
        });
        return;
      }

      final firstResult = results.first as Map<String, dynamic>;
      final lat = firstResult['latitude'];
      final lon = firstResult['longitude'];
      final foundCity = (firstResult['name'] ?? trimmedCity).toString();
      final country = (firstResult['country'] ?? '').toString();

      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,wind_speed_10m,weather_code',
      );
      final weatherResponse = await http
        .get(weatherUrl)
        .timeout(Duration(seconds: 10));
      
      if(weatherResponse.statusCode!=200){
        if(!mounted){
          return;
        }
        setState(() {
          errorMessage="weather error: ${weatherResponse.statusCode}";
        });
        return;
      }
      final weatherData = jsonDecode(weatherResponse.body) as Map<String, dynamic>;
      final current = weatherData['current'] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        cityName = foundCity;
        countryName = country;
        temperature = (current['temperature_2m'] as num?)?.toDouble();
        windSpeed = (current['wind_speed_10m'] as num?)?.toDouble();
        weatherCode = (current['weather_code'] as num?)?.toInt();
      });
    }
    catch(e){
      if(!mounted){
        return;
      }
      setState(() {
        errorMessage= "Failed: $e";
      });
    }
    finally {
      if(mounted){
        setState(() =>isLoading=false);
      }
    }
  }

  @override
  void dispose(){
    _cityController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final locationText = (cityName==null)? '' : (countryName != null && countryName!.isNotEmpty)? '$cityName, $countryName' : cityName!;
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: Scaffold(
        appBar: AppBar(
          leading: Icon(Icons.cloud,color: Colors.white,size: 30,),
          title: Text("WeatherPulse"),titleTextStyle: TextStyle(color: Colors.white,fontSize: 30),
          backgroundColor: const Color.fromARGB(255, 20, 42, 81),
        ),

        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('bckgrnd.jpeg',fit: BoxFit.cover,),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    suffixIconColor: const Color.fromARGB(255, 20, 42, 81),
                    hintText: "Enter city name...",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (value) =>fetchWeatherByCity(value),
                ),
          
                SizedBox(height: 30),
          
                if (isLoading)
                  CircularProgressIndicator()

                else if 
                  (errorMessage != null)
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  )
                else if (temperature==null)
                  Text( 
                    'Search a city name to find weather details.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                     fontSize: 25,
                     fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color:  const Color.fromARGB(255, 22, 55, 112),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        Text(
                          locationText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10,),
                        Icon(
                          _weatherIcon(weatherCode),
                          size: 65,
                          color: const Color.fromARGB(255, 237, 228, 202),
                        ),
                        SizedBox(height: 10,),
                        Text(
                          _weatherLabel(weatherCode),
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10,),
                        Text(
                          'Celsius ${temperature!.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.air, 
                              color: const Color.fromARGB(255, 131, 147, 176),
                              
                            ),
                            SizedBox(width: 10,),
                            Text(
                              'wind : ${windSpeed?.toStringAsFixed(1)??'-'} km/h',
                              style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                              ),
                            )
                          ],
                        )

                      ],
                    ),
                  )
          
                
              ],
            ),
          
          ),
          ],
        )
      ),
    );
  }
}