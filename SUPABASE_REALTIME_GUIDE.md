# Supabase Realtime Implementation Guide

## Overview
This guide explains the Supabase Realtime Stream implementation added to the Afia Wellness Flutter app. The implementation allows automatic UI updates when database records change, eliminating the need for manual polling and reducing "jerk" during refreshes.

## Architecture

### Service Layer
**File:** `lib/core/services/realtime_stream_service.dart`

The `RealtimeStreamService` is a singleton service that manages Supabase Realtime streams for the entire application.

#### Key Features:
- **Automatic connection management** - Handles stream lifecycle automatically
- **Error handling and reconnection** - Gracefully handles connection errors
- **Support for INSERT, UPDATE, DELETE events** - Listens to all database changes
- **Type-safe stream handling** - Returns properly typed data streams
- **Multiple table support** - Can manage streams for any table

#### Example Usage:

```dart
import 'package:afiawellness/core/services/realtime_stream_service.dart';

// Get stream for webhook_events
final stream = RealtimeStreamService.instance.getWebhookEventsStream();

// Listen to changes
stream.listen((events) {
  // UI automatically updates when new events are inserted/updated
  print('Received ${events.length} webhook events');
});
```

### Available Streams

#### 1. Webhook Events Stream
```dart
Stream<List<Map<String, dynamic>>> getWebhookEventsStream({String? externalId})
```
Listens to the `webhook_events` table for real-time updates from Sahha webhooks.

#### 2. Family Members Stream
```dart
Stream<List<Map<String, dynamic>>> getFamilyMembersStream(String userId)
```
Listens to the `family_members` table for changes in family member data.

#### 3. Notifications Stream
```dart
Stream<List<Map<String, dynamic>>> getNotificationsStream(String userId)
```
Listens to the `notifications` table for new notifications.

## Integration Examples

### Example 1: Using Webhook Events Stream in a Provider

```dart
import 'package:afiawellness/core/services/realtime_stream_service.dart';

class WebhookProvider extends ChangeNotifier {
  StreamSubscription? _webhookSub;
  List<Map<String, dynamic>> _webhookEvents = [];
  
  WebhookProvider() {
    _initializeStream();
  }
  
  void _initializeStream() {
    final stream = RealtimeStreamService.instance.getWebhookEventsStream();
    
    _webhookSub = stream.listen(
      (events) {
        _webhookEvents = events;
        notifyListeners(); // UI will update automatically
      },
      onError: (error) {
        debugPrint('Webhook stream error: $error');
      },
    );
  }
  
  @override
  void dispose() {
    _webhookSub?.cancel();
    super.dispose();
  }
  
  List<Map<String, dynamic>> get webhookEvents => _webhookEvents;
}
```

### Example 2: Using StreamBuilder in UI

```dart
import 'package:flutter/material.dart';
import 'package:afiawellness/core/services/realtime_stream_service.dart';

class WebhookEventsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userId = 'current-user-id';
    
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: RealtimeStreamService.instance.getWebhookEventsStream(
        externalId: userId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        
        final events = snapshot.data ?? [];
        
        return ListView.builder(
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return ListTile(
              title: Text(event['event_type'] ?? ''),
              subtitle: Text(event['created_at'] ?? ''),
            );
          },
        );
      },
    );
  }
}
```

### Example 3: Integrating with HomeProvider (Recommended)

Update `lib/features/home/viewmodel/home_provider.dart`:

```dart
class HomeProvider extends ChangeNotifier {
  StreamSubscription? _familyMembersSub;
  
  Future<void> initialize() async {
    // ... existing initialization code
    
    // Add realtime subscription for family members
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId != null) {
      _familyMembersSub = RealtimeStreamService.instance
          .getFamilyMembersStream(userId)
          .listen((members) {
        _updateFamilyMembers(members);
      });
    }
  }
  
  void _updateFamilyMembers(List<Map<String, dynamic>> data) {
    final members = data.map((row) => FamilyMember.fromMap(row)).toList();
    setFamilyMembers(members);
  }
  
  @override
  void dispose() {
    _familyMembersSub?.cancel();
    super.dispose();
  }
}
```

## Benefits of Realtime Implementation

### 1. Eliminates "Jerk" During Refresh
- **Before:** Manual polling with `setState()` caused entire widget tree rebuilds
- **After:** Stream updates only when data changes, smooth UI updates

### 2. Real-time Updates
- Changes from other devices/users appear instantly
- No need to manually refresh

### 3. Reduced Server Load
- No polling every X seconds
- Only receives updates when data actually changes

### 4. Better User Experience
- Instant feedback on data changes
- More responsive interface
- Lower battery consumption

## Database Setup

Ensure your Supabase tables have RLS (Row Level Security) policies configured:

```sql
-- Example RLS policy for webhook_events
CREATE POLICY "Users can view their own webhook events"
ON webhook_events FOR SELECT
USING (auth.uid() = user_id OR external_id = auth.uid()::text);

-- Enable realtime for the table
ALTER PUBLICATION supabase_realtime ADD TABLE webhook_events;
```

## Error Handling

The service includes built-in error handling:

```dart
stream.listen(
  (data) {
    // Handle data
  },
  onError: (error) {
    // Errors are logged and can be handled here
    debugPrint('Stream error: $error');
  },
);
```

## Performance Considerations

1. **Automatic Cleanup**: Streams are automatically cleaned up when no longer needed
2. **Connection Pooling**: Reuses existing connections when possible
3. **Memory Management**: Properly disposes resources to prevent memory leaks

## Testing

To test the realtime functionality:

1. Open the app on two devices
2. Make a change on one device (e.g., add a family member)
3. Observe the change appear instantly on the other device

## Migration from Polling

If you're replacing existing polling code:

### Before (Polling):
```dart
Timer? _refreshTimer;

void startPolling() {
  _refreshTimer = Timer.periodic(Duration(seconds: 5), (_) {
    loadData(); // Causes setState() and rebuild
  });
}
```

### After (Realtime):
```dart
StreamSubscription? _dataSub;

void initializeRealtime() {
  _dataSub = RealtimeStreamService.instance
      .getTableStream()
      .listen((data) {
    // Smooth update, only when data changes
    updateData(data);
  });
}
```

## Troubleshooting

### Issue: Stream not receiving updates
**Solution:** Check that Realtime is enabled for the table in Supabase dashboard

### Issue: Permission denied
**Solution:** Verify RLS policies allow the current user to read the table

### Issue: High memory usage
**Solution:** Ensure streams are properly disposed in `dispose()` methods

## Future Enhancements

Potential improvements for the realtime system:

1. Add connection status indicator
2. Implement automatic reconnection with exponential backoff
3. Add offline support with local caching
4. Implement optimistic updates

## Additional Resources

- [Supabase Realtime Documentation](https://supabase.com/docs/guides/realtime)
- [Flutter StreamBuilder Documentation](https://api.flutter.dev/flutter/widgets/StreamBuilder-class.html)
- [Supabase Flutter Package](https://pub.dev/packages/supabase_flutter)
