import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/additional_info_item.dart';
import 'package:weather_app/hourly_forecast_item.dart';
//import 'package:weather_app/main.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/secret.dart';

class CuacaScreen extends StatefulWidget {
  const CuacaScreen({super.key});

  @override
  State<CuacaScreen> createState() => _CuacaScreenState();
}

class _CuacaScreenState extends State<CuacaScreen> {

  late Future<Map<String, dynamic>> weaather;
   Future<Map<String,dynamic>> getCurrentWeather() async{

    String kota = 'Jagakarsa';
    try{
      final res = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$kota&APPID=$openWeatherApiKey',
        ),
      );
      
      final data = jsonDecode(res.body);

      if(int.parse(data['cod'])!= 200){
        throw 'Unexpected Error Occurred';
      }

      return data;

    }catch(e){
      throw e.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    weaather = getCurrentWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text(
              'Weather App',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: (){
                setState(() {
                  weaather = getCurrentWeather();
                });
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: FutureBuilder(
          future: weaather,
          builder: (context, asyncSnapshot) {

            if(asyncSnapshot.connectionState == ConnectionState.waiting){
              return const Center(
                  child: CircularProgressIndicator.adaptive()
              );
            }
            if(asyncSnapshot.hasError){
              return Center(
                  child: Text(asyncSnapshot.error.toString())
              );
            }

            final data = asyncSnapshot.data!;

            final currentTemp = data['list'][0]['main']['temp'];
            final currentSky = data['list'][0]['weather'][0]['main'];
            final currentPressure = data['list'][0]['main']['pressure'];
            final currentHumidity = data['list'][0]['main']['humidity'];
            final currentWindSp = data['list'][0]['wind']['speed'];


            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //main card
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 10,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius : BorderRadius.circular(10),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child:  Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '$currentTemp K',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16,),
                                Icon(
                                  currentSky == 'Clouds' || currentSky == 'Rain'
                                      ? Icons.cloud
                                      : Icons.sunny,
                                  size: 64,
                                ),
                                const SizedBox(height: 16,),
                                Text(
                                  currentSky,
                                  style: const TextStyle(
                                    fontSize: 20
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20,),
                  //weather forecast
                  Align(
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      'Hourly Forecast',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),

                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      itemCount: 5,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context,index){
                        final time = DateTime.parse(data['list'][index+1]['dt_txt'].toString());
                          return HourlyForecastItem(
                              time: DateFormat('Hm').format(time),
                              icon: data['list'][index+1]['weather'][0]['main'] == 'Clouds' || data['list'][index+1]['weather'][0]['main'] == 'Rain' ? Icons.cloud:Icons.sunny,
                              temperature: data['list'][index+1]['main']['temp'].toString()
                          );
                        }
                    ),
                  ),

                  //Additional Information
                  const SizedBox(height: 20),
                  const Text(
                    'Additional Information',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AdditonalInfoItem(
                        icon:Icons.water_drop,
                        label: 'Humidity',
                        value: '$currentHumidity'
                      ),
                      AdditonalInfoItem(
                          icon:Icons.air,
                          label: 'Wind Speed',
                          value: '$currentWindSp'
                      ),
                      AdditonalInfoItem(
                          icon:Icons.beach_access,
                          label: 'Pressure',
                          value: '$currentPressure'
                      )
                    ],
                  )
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}



