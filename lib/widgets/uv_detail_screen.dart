import 'package:material_ui/material_ui.dart';
import 'package:weather_forcast/widgets/protection.dart';

class UvDetailScreen extends StatelessWidget {
  final double longitude;
  final double latitude;
  const UvDetailScreen({super.key, required this.longitude, required this.latitude});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1E202C),
      appBar: AppBar(
        backgroundColor: Color(0xFF1E202C),
        elevation: 0,
        leading: IconButton(onPressed: () {
          Navigator.pop(context);
        }, 
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 20,)),
        title: Text("UV Index", style: TextStyle(color: Colors.white, fontSize: 18,
        fontWeight: FontWeight.bold),),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Protection(
            latitude: latitude,
            longitude: longitude,
          isDetailScreen: true,
        ),
      ),
      
    );
  }
}
