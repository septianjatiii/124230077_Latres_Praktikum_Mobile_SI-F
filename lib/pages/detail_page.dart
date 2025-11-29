import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert'; 
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'auth_page.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailPage extends StatefulWidget {
  final String type;
  final String id;
  final String username;

  DetailPage({
    required this.type,
    required this.id,
    required this.username,
  });

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map? data;
  bool loading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  
  // SANITIZE TEXT 
 
  String sanitize(dynamic raw) {
    if (raw == null) return "";
    String s = raw.toString();

   
    try {
     
      s = utf8.decode(latin1.encode(s));
    } catch (e) {
    
    }

 
    s = s.replaceAll(RegExp(r'<[^>]*>'), '');

    final map = {
      '&nbsp;': ' ',
      '&amp;': '&',
      '&quot;': '"',
      '&apos;': "'",
      '&#39;': "'",
      '&#8217;': "'", 
      '&#8220;': '"',
      '&#8221;': '"', 
      '&gt;': '>',
      '&lt;': '<',
    };
    map.forEach((k, v) => s = s.replaceAll(k, v));

    return s.trim();
  }

 
  // FORMAT DATE 
  String formatEnglishDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      return DateFormat("MMMM d, yyyy", "en_US").format(d);
    } catch (e) {
      return raw;
    }
  }


  // LOAD DETAIL

  Future<void> loadDetail() async {
    final res = await ApiService.getDetail(widget.type, widget.id);

    if (res is String) {
      setState(() {
        errorMsg = res;
        loading = false;
      });
      return;
    }

    setState(() {
      data = res;
      loading = false;
    });
  }

  
  void openOriginal() {
    final url = data?["url"];
    if (url == null) return;
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }


  // CONFIRM LOGOUT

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

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    
    final title = sanitize(data?["title"]);
    final summary = sanitize(data?["summary"]);
    final imageUrl = data?["image_url"] ?? "";
    final site = sanitize(data?["news_site"]);

    final authorsRaw = data?["authors"] ?? [];
    final authors = (authorsRaw is List && authorsRaw.isNotEmpty)
        ? authorsRaw.map((a) => a["name"] ?? "").join(", ")
        : "Unknown Authors";

    final published =
        data?["published_at"] != null ? formatEnglishDate(data!["published_at"]) : "-";
    final updated =
        data?["updated_at"] != null ? formatEnglishDate(data!["updated_at"]) : "-";

    return Scaffold(
      backgroundColor: Color(0xFFF6EEFF),

      appBar: AppBar(
        title: Text("DETAIL", style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 3,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: () => confirmLogout()),
        ],
      ),

    
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openOriginal,
        backgroundColor: Colors.white,
        label: Row(
          children: [
            Icon(Icons.open_in_new),
            SizedBox(width: 6),
            Text("See More", style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : errorMsg != null
              ? Center(child: Text(errorMsg!))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // ======================== IMAGE CARD ========================
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: imageUrl.isNotEmpty
                              ? Image.network(imageUrl, width: double.infinity, fit: BoxFit.cover)
                              : Container(
                                  height: 200,
                                  color: Colors.grey[300],
                                  child: Icon(Icons.broken_image,
                                      size: 40, color: Colors.grey[700]),
                                ),
                        ),
                      ),

                      SizedBox(height: 20),

                      // ======================== INFO CARD ========================
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title,
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      height: 1.3)),

                              SizedBox(height: 12),

                              // AUTHORS
                              Row(
                                children: [
                                  Icon(Icons.person, color: Colors.deepPurple, size: 18),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      authors,
                                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 10),

                              // NEWS SITE
                              Row(
                                children: [
                                  Icon(Icons.public, color: Colors.deepPurple, size: 18),
                                  SizedBox(width: 6),
                                  Text(site,
                                      style: TextStyle(
                                          color: Colors.grey[700], fontSize: 14)),
                                ],
                              ),

                              SizedBox(height: 10),

                              // PUBLISH DATE
                              Row(
                                children: [
                                  Icon(Icons.calendar_today, color: Colors.deepPurple, size: 18),
                                  SizedBox(width: 6),
                                  Text("Published: $published",
                                      style: TextStyle(color: Colors.grey[700])),
                                ],
                              ),

                              SizedBox(height: 6),

                              // UPDATE DATE
                              Row(
                                children: [
                                  Icon(Icons.update, color: Colors.deepPurple, size: 18),
                                  SizedBox(width: 6),
                                  Text("Updated: $updated",
                                      style: TextStyle(color: Colors.grey[700])),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      // ======================== SUMMARY CARD ========================
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: Text(
                            summary,
                            style: TextStyle(fontSize: 16, height: 1.6),
                          ),
                        ),
                      ),

                      SizedBox(height: 30),
                    ],
                  ),
                ),
    );
  }
}