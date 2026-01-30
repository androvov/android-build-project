import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/session.dart';
import '../models/game.dart';
import '../services/session_service.dart';
import '../services/game_service.dart';
import '../services/battery_service.dart';

class SessionFormScreen extends StatefulWidget {
  final String? gameId;

  const SessionFormScreen({super.key, this.gameId});

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _notesController;
  String? _selectedGameId;
  DateTime _sessionDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();
  String _mood = 'Good';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedGameId = widget.gameId;
    _notesController = TextEditingController();
    _startTime = TimeOfDay(
      hour: DateTime.now().hour - 1,
      minute: DateTime.now().minute,
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _checkCriticalBattery() async {
    final batteryService = context.read<BatteryService>();
    if (batteryService.isCriticalBattery) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => _buildCriticalBatteryDialog(),
      );
      return result ?? false;
    }
    return true;
  }

  Widget _buildCriticalBatteryDialog() {
    final darkPurple = const Color(0xFF3A1B5A);
    final pureWhite = const Color(0xFFFFFFFF);

    return AlertDialog(
      backgroundColor: darkPurple,
      title: Text('Critical Battery', style: TextStyle(color: pureWhite)),
      content: Text(
        'Battery critically low. Save now or risk losing changes.',
        style: TextStyle(color: pureWhite),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel', style: TextStyle(color: pureWhite)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Save Now', style: TextStyle(color: pureWhite)),
        ),
      ],
    );
  }

  Future<void> _saveSession() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGameId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a game')));
      return;
    }

    final canProceed = await _checkCriticalBattery();
    if (!canProceed) return;

    final startDateTime = DateTime(
      _sessionDate.year,
      _sessionDate.month,
      _sessionDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    final endDateTime = DateTime(
      _sessionDate.year,
      _sessionDate.month,
      _sessionDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    if (endDateTime.isBefore(startDateTime) ||
        endDateTime.isAtSameMomentAs(startDateTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    final durationMinutes = endDateTime.difference(startDateTime).inMinutes;
    if (durationMinutes > 720) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          final darkPurple = const Color(0xFF3A1B5A);
          final pureWhite = const Color(0xFFFFFFFF);
          return AlertDialog(
            backgroundColor: darkPurple,
            title: Text('Long Session', style: TextStyle(color: pureWhite)),
            content: Text(
              'Session duration is over 12 hours. Continue?',
              style: TextStyle(color: pureWhite),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel', style: TextStyle(color: pureWhite)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Continue', style: TextStyle(color: pureWhite)),
              ),
            ],
          );
        },
      );
      if (result != true) return;
    }

    setState(() => _isLoading = true);

    final session = Session(
      gameId: _selectedGameId!,
      date: _sessionDate,
      startTime: startDateTime,
      endTime: endDateTime,
      mood: _mood,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    final success = await context.read<SessionService>().addSession(session);

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session logged successfully'),
          backgroundColor: Color(0xFF6FCF97),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save session'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: deepBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: pureWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Log Session', style: TextStyle(color: pureWhite)),
        actions: [
          if (_isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: goldenYellow,
                    strokeWidth: 2,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(Icons.check, color: pureWhite),
              onPressed: _saveSession,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Consumer<GameService>(
              builder: (context, gameService, child) {
                final games = gameService.games;
                if (games.isEmpty) {
                  return Text(
                    'No games available',
                    style: TextStyle(color: mutedGray),
                  );
                }

                return DropdownButtonFormField<String>(
                  value: _selectedGameId,
                  style: TextStyle(color: pureWhite),
                  dropdownColor: darkPurple,
                  decoration: InputDecoration(
                    labelText: 'Game *',
                    labelStyle: TextStyle(color: mutedGray),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: darkPurple),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: goldenYellow),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: games.map((game) {
                    return DropdownMenuItem(
                      value: game.id,
                      child: Text(game.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedGameId = value);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Session Date', style: TextStyle(color: mutedGray)),
              subtitle: Text(
                '${_sessionDate.day}/${_sessionDate.month}/${_sessionDate.year}',
                style: TextStyle(color: pureWhite),
              ),
              trailing: Icon(Icons.calendar_today, color: goldenYellow),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _sessionDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: goldenYellow,
                          surface: darkPurple,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (date != null) {
                  setState(() => _sessionDate = date);
                }
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Start Time', style: TextStyle(color: mutedGray)),
              subtitle: Text(
                _startTime.format(context),
                style: TextStyle(color: pureWhite),
              ),
              trailing: Icon(Icons.access_time, color: goldenYellow),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _startTime,
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: goldenYellow,
                          surface: darkPurple,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (time != null) {
                  setState(() => _startTime = time);
                }
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('End Time', style: TextStyle(color: mutedGray)),
              subtitle: Text(
                _endTime.format(context),
                style: TextStyle(color: pureWhite),
              ),
              trailing: Icon(Icons.access_time, color: goldenYellow),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _endTime,
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: goldenYellow,
                          surface: darkPurple,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (time != null) {
                  setState(() => _endTime = time);
                }
              },
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _mood,
              style: TextStyle(color: pureWhite),
              dropdownColor: darkPurple,
              decoration: InputDecoration(
                labelText: 'Mood',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: Session.moods.map((mood) {
                return DropdownMenuItem(
                  value: mood,
                  child: Row(
                    children: [
                      Text(
                        Session.getMoodEmoji(mood),
                        style: TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(mood),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _mood = value!);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              style: TextStyle(color: pureWhite),
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Session Notes',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: goldenYellow,
                foregroundColor: deepBlack,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text(
                'Log Session',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
