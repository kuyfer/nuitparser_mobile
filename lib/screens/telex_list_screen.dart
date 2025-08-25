import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../models/telex_model.dart';
import '../services/api_service.dart';

class TelexListScreen extends StatefulWidget {
  @override
  _TelexListScreenState createState() => _TelexListScreenState();
}

class _TelexListScreenState extends State<TelexListScreen> {
  final RefreshController _refreshController = RefreshController();
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final telexModel = Provider.of<TelexModel>(context, listen: false);
      telexModel.loadTelexes(_apiService);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Telex Messages'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              final telexModel = Provider.of<TelexModel>(context, listen: false);
              telexModel.refreshTelexes(_apiService);
            },
          ),
        ],
      ),
      body: Consumer<TelexModel>(
        builder: (context, telexModel, child) {
          // Show error message if there is one
          if (telexModel.error.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    telexModel.error,
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      telexModel.clearError();
                      telexModel.refreshTelexes(_apiService);
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show loading indicator on first load
          if (telexModel.telexes.isEmpty && telexModel.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          // Show empty state if no telexes
          if (telexModel.telexes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No telex messages available'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      telexModel.refreshTelexes(_apiService);
                    },
                    child: Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          return SmartRefresher(
            controller: _refreshController,
            enablePullDown: true,
            enablePullUp: telexModel.hasMore,
            onRefresh: () async {
              await telexModel.loadTelexes(_apiService, refresh: true);
              _refreshController.refreshCompleted();
            },
            onLoading: () async {
              await telexModel.loadTelexes(_apiService);
              _refreshController.loadComplete();
            },
            child: ListView.builder(
              itemCount: telexModel.telexes.length + (telexModel.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= telexModel.telexes.length) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final telex = telexModel.telexes[index];
                return TelexListItem(telex: telex);
              },
            ),
          );
        },
      ),
    );
  }
}

class TelexListItem extends StatelessWidget {
  final TelexResponse telex;

  const TelexListItem({Key? key, required this.telex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Raw Telex:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                telex.raw,
                style: TextStyle(fontFamily: 'Monospace', fontSize: 14),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Parsed Data:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text('ID: ${telex.parsed.id}'),
            SizedBox(height: 4),
            Text('Content: ${telex.parsed.content}'),
            SizedBox(height: 4),
            Text('Timestamp: ${telex.parsed.timestamp.toString()}'),
          ],
        ),
      ),
    );
  }
}