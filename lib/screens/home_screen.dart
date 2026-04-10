import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/banner_model.dart';
import '../models/home_stream_model.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  late Future<List<HomeBanner>> bannerFuture;
  late Future<HomeStream> streamFuture;
  @override
  void initState() {
    super.initState();
    bannerFuture = apiService.fetchHomeBanners();
    streamFuture = apiService.fetchHomeStreams();
  }

  Widget _buildCoursesSection() {
    return FutureBuilder<HomeStream>(
      future: streamFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Text("Failed to load courses");
        }

        final stream = snapshot.data;

        if (stream == null || stream.courses.isEmpty) {
          return const Text("No courses available");
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stream.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: stream.courses.length,
                itemBuilder: (context, index) {
                  final course = stream.courses[index];

                  return Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// IMAGE
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            ApiService.bannerImageUrl(course.image),
                            height: 100,
                            width: 150,
                            fit: BoxFit.cover,
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// TITLE
                        Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 4),

                        /// CLASS + SUBJECT
                        Text(
                          "${course.className} • ${course.subject}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBannerSection() {
    return FutureBuilder<List<HomeBanner>>(
      future: bannerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Container(
            height: 180,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'Failed to load banner image',
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final banners = snapshot.data ?? [];
        if (banners.isEmpty) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('No banner available')),
          );
        }

        final banner = banners.first;
        final imageUrl = banner.bannerUrl.isNotEmpty
            ? ApiService.bannerImageUrl(banner.bannerUrl)
            : ApiService.bannerImageUrl(banner.bannerImg);

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const Text('Unable to load banner'),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE91E63), Color(0xFFFF9800)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: const Text(
          "Ekluvya",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        foregroundColor: Colors.white,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBannerSection(),
              const SizedBox(height: 24),
              _buildCoursesSection(),
              const SizedBox(height: 24),
              const Text(
                "Welcome to Ekluvya",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('token');
                  Navigator.pushReplacementNamed(context, '/');
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                child: const Text("Logout"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
