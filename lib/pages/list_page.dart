import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert'; 
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'auth_page.dart';
import 'detail_page.dart';

class ListPage extends StatefulWidget {
  final String type;
  final String username;

  ListPage({required this.type, required this.username});

  @override
  _ListPageState createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List items = [];
  List filteredItems = [];
  bool loading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    loadData();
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

 
  // Format tanggal 
 
  String formatEnglishDate(String raw) {
    try {
      final date = DateTime.parse(raw);
      return DateFormat("MMMM d, yyyy", "en_US").format(date);
    } catch (e) {
      return raw;
    }
  }

 
  // LOAD DATA 
  Future<void> loadData() async {
    setState(() {
      loading = true;
      errorMsg = null;
    });

    final res = await ApiService.getList(widget.type);

    if (res is String) {
      setState(() {
        errorMsg = res;
        loading = false;
      });
      return;
    }

    if (res is List) {
      items = res;
      filteredItems = [...items];
    }

    setState(() => loading = false);
  }

 
  // SEARCH 
  void filterSearch(String query) {
    query = query.toLowerCase().trim();

    if (query.isEmpty) {
      setState(() => filteredItems = [...items]);
      return;
    }

    setState(() {
      filteredItems = items.where((item) {
        final title = sanitize(item["title"]).toLowerCase();
        final site = sanitize(item["news_site"]).toLowerCase();

        return title.contains(query) || site.contains(query);
      }).toList();
    });
  }


  // KONFIRMASI LOGOUT
  Future<void> confirmLogout() async {    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Logout"),
        content: Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("No"),
          ),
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


  Widget buildNewsCard(item) {
  
    final title = sanitize(item["title"]);
    final site = sanitize(item["news_site"]);
    
    final img = item["image_url"] ?? "";
    final dateRaw = item["published_at"] ?? "";
    final formattedDate =
        dateRaw.isNotEmpty ? formatEnglishDate(dateRaw) : "-";

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPage(
              type: widget.type,
              id: item["id"].toString(),
              username: widget.username,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 5),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======================== IMAGE ========================
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              child: img.isNotEmpty
                  ? Image.network(
                      img,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.grey[300],
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image,
                          size: 40, color: Colors.grey[700]),
                    ),
            ),

            // ======================== TITLE + SITE + DATE ========================
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: 10),

                  // SITE + DATE
                  Row(
                    children: [
                      // NEWS SITE
                      Expanded(
                        child: Text(
                          site,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),

                      // DATE
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

 
  // UI PAGE
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6EEFF),
      appBar: AppBar(
        title: Text(
          widget.type.toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => confirmLogout(),
          ),
        ],
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : errorMsg != null
              ? Center(child: Text(errorMsg!))
              : Column(
                  children: [
                    // ================= SEARCH BAR =================
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      child: TextField(
                        onChanged: filterSearch,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: "Search news",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),

                    // ================= LIST BERITA =================
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredItems.length,
                        separatorBuilder: (_, __) => SizedBox(height: 20),
                        itemBuilder: (_, i) => buildNewsCard(filteredItems[i]),
                      ),
                    ),
                  ],
                ),
    );
  }
}