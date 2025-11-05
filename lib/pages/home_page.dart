import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:myapp/pages/explore_page.dart';
import 'package:myapp/pages/profile_page.dart';
import 'package:myapp/pages/reels_page.dart';
import 'package:myapp/pages/video_upload_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 1) { // The "Create" button
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const VideoUploadPage()),
      );
    } else {
      setState(() {
        _selectedIndex = index > 1 ? index - 1 : index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    final List<Widget> widgetOptions = <Widget>[
      const ExplorePage(),
      const ReelsPage(),
      if (currentUserId != null) ProfilePage(userId: currentUserId),
    ];

    return Scaffold(
      body: Center(
        child: widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Explore',
            tooltip: 'Explore new content',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline, size: 40),
            label: 'Create',
            tooltip: 'Create a new post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.movie_outlined),
            activeIcon: Icon(Icons.movie),
            label: 'Reels',
            tooltip: 'Watch short videos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
            tooltip: 'View your profile',
          ),
        ],
        currentIndex: _selectedIndex > 1 ? _selectedIndex + 1 : _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
