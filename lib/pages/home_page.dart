import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import 'auth_page.dart';
import 'list_page.dart';

class HomePage extends StatefulWidget {
  final String username;
  HomePage({required this.username});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? avatarBase64;
  final ImagePicker _picker = ImagePicker();
  bool loadingAvatar = true;

  @override
  void initState() {
    super.initState();
    loadAvatar();
  }

  Future<void> loadAvatar() async {
    final saved = await AuthService.getAvatarForUser(widget.username);
    setState(() {
      avatarBase64 = saved;
      loadingAvatar = false;
    });
  }

  // KONFIRMASI LOGOUT
  Future<void> confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Logout"),
        content: Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("No")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (yes == true) {
      await AuthService.logout();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => AuthPage()),
        (_) => false,
      );
    }
  }

  
  // PILIH GAMBAR
  Future<void> pickImage(ImageSource source) async {  try {
      final XFile? picked = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1200);
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final base64Str = base64Encode(bytes);

      await AuthService.setAvatarForUser(widget.username, base64Str);

      setState(() => avatarBase64 = base64Str);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal mengambil gambar")));
    }
  }

  void showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Wrap(children: [
        ListTile(
          leading: Icon(Icons.camera_alt),
          title: Text("Open camera"),
          onTap: () {
            Navigator.pop(ctx);
            pickImage(ImageSource.camera);
          },
        ),
        ListTile(
          leading: Icon(Icons.photo_library),
          title: Text("Open gallery"),
          onTap: () {
            Navigator.pop(ctx);
            pickImage(ImageSource.gallery);
          },
        ),
        if (avatarBase64 != null)
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text("Delete photo", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(ctx);
              removeAvatar();
            },
          ),
      ]),
    );
  }

  Future<void> removeAvatar() async {
    await AuthService.removeAvatarForUser(widget.username);
    setState(() => avatarBase64 = null);
  }

  // AVATAR
  Widget buildAvatar() {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      // AVATAR IMAGE OR INITIAL
      CircleAvatar(
        radius: 36,
        backgroundColor: Colors.deepPurple.shade100,
        backgroundImage: avatarBase64 != null
            ? MemoryImage(Uint8List.fromList(base64Decode(avatarBase64!)))
            : null,
        child: avatarBase64 == null
            ? Text(
                widget.username[0].toUpperCase(),
                style: TextStyle(fontSize: 26, color: Colors.deepPurple),
              )
            : null,
      ),

    
      Positioned(
        bottom: -2,
        right: -2,
        child: Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 4),
            ],
          ),
          child: Icon(Icons.edit, size: 18, color: Colors.deepPurple),
        ),
      ),
    ],
  );
}


  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6EEFF),
      appBar: AppBar(
        elevation: 3,
        centerTitle: true,
        title: Text("Home", style: TextStyle(fontWeight: FontWeight.w600)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => confirmLogout(),
          )
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            // PROFILE SECTION
            Row(
              children: [
                GestureDetector(onTap: showAvatarOptions, child: buildAvatar()),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Hello,", style: TextStyle(color: Colors.grey.shade700)),
                    Text(widget.username, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),

            SizedBox(height: 20),

            // CARD WELCOME
            Container(
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  SizedBox(height: 6),
                  Text(
                    "Explore the latest news, blogs and reports about aerospace.",
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // MENU GRID
            Expanded(
              child: GridView(
                physics: BouncingScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 700 ? 2 : 1,
                    childAspectRatio: 3.6,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16),
                children: [
                  menuCard("Articles", Icons.article, Colors.deepPurple, "articles"),
                  menuCard("Blogs", Icons.rss_feed, Colors.teal, "blogs"),
                  menuCard("Reports", Icons.report, Colors.orange, "reports"),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget menuCard(String title, IconData icon, Color color, String type) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ListPage(type: type, username: widget.username)));
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
        ]),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(.15)),
              child: Icon(icon, color: color, size: 26),
            ),
            SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              SizedBox(height: 5),
              Text("View $title", style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
            ])),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }
}
