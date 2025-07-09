import 'package:flutter/material.dart';
import 'package:jal/Greywater.dart';
import 'package:jal/composit.dart';

class WaterReusePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            SizedBox(width: 6),
            Text(
              'Water Re-use Techniques',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18,),
            ),
          ],
        ),

      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCarouselItem(Icons.local_florist, 'Greywater \nRecycling', () {
                    // Navigate to GreywaterGuide screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => GreywaterApp()),
                    );
                  }),

                  SizedBox(width: 16),
                  _buildCarouselItem(Icons.terrain, 'Composting \nWastewater', () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => CompostApp()),
                    );
                    // Handle onTap for Soil Type
                  }),
                ],
              ),
            ],
          ),
        ),
      ),

      // // Floating Action Button
    );
  }

  Widget _buildCarouselItem(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.orange),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}