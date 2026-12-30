import 'package:flutter/material.dart';

void main() {
  runApp(const LivestockHealthDiaryApp());
}

class LivestockHealthDiaryApp extends StatelessWidget {
  const LivestockHealthDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Livestock Health Diary',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6B45)),
      ),
      home: const HealthDiaryPage(),
    );
  }
}

class HealthRecord {
  const HealthRecord({
    required this.id,
    required this.name,
    required this.targetType,
    required this.observation,
    required this.date,
    required this.followUpNeeded,
  });

  final String id;
  final String name;
  final String targetType; // 'Animal' or 'Group'
  final String observation;
  final DateTime date;
  final bool followUpNeeded;

  HealthRecord copyWith({
    String? name,
    String? targetType,
    String? observation,
    DateTime? date,
    bool? followUpNeeded,
  }) {
    return HealthRecord(
      id: id,
      name: name ?? this.name,
      targetType: targetType ?? this.targetType,
      observation: observation ?? this.observation,
      date: date ?? this.date,
      followUpNeeded: followUpNeeded ?? this.followUpNeeded,
    );
  }
}

String formatDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class HealthDiaryPage extends StatefulWidget {
  const HealthDiaryPage({super.key});

  @override
  State<HealthDiaryPage> createState() => _HealthDiaryPageState();
}

class _HealthDiaryPageState extends State<HealthDiaryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _followUpOnly = false;

  final List<HealthRecord> _records = [
    HealthRecord(
      id: 'sample-1',
      name: 'Cow #104',
      targetType: 'Animal',
      observation: 'Mild limping on rear left leg. Recheck gait tomorrow.',
      date: DateTime.now(),
      followUpNeeded: true,
    ),
    HealthRecord(
      id: 'sample-2',
      name: 'Pen B Calves',
      targetType: 'Group',
      observation: 'Good appetite and active behavior during morning check.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      followUpNeeded: false,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _pendingFollowUpCount =>
      _records.where((record) => record.followUpNeeded).length;

  List<HealthRecord> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _records.where((record) {
      if (_followUpOnly && !record.followUpNeeded) return false;
      if (query.isEmpty) return true;

      return record.name.toLowerCase().contains(query) ||
          record.targetType.toLowerCase().contains(query) ||
          record.observation.toLowerCase().contains(query) ||
          formatDate(record.date).contains(query);
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  Future<void> _openAddRecordSheet() async {
    final newRecord = await showModalBottomSheet<HealthRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddRecordSheet(),
    );

    if (newRecord == null) return;
    setState(() {
      _records.add(newRecord);
    });
  }

  void _toggleFollowUp(String id) {
    setState(() {
      final index = _records.indexWhere((record) => record.id == id);
      if (index != -1) {
        final current = _records[index];
        _records[index] =
            current.copyWith(followUpNeeded: !current.followUpNeeded);
      }
    });
  }

  void _deleteRecord(HealthRecord record) {
    final index = _records.indexOf(record);
    if (index == -1) return;

    setState(() {
      _records.removeAt(index);
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${record.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _records.insert(index.clamp(0, _records.length), record);
              });
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final records = _filteredRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Livestock Health Diary'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecordSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add Entry'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search animal, group, observation, or date...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: Text('All (${_records.length})'),
                  selected: !_followUpOnly,
                  onSelected: (_) => setState(() => _followUpOnly = false),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Follow-up Needed ($_pendingFollowUpCount)'),
                  selected: _followUpOnly,
                  onSelected: (_) =>
                      setState(() => _followUpOnly = !_followUpOnly),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: records.isEmpty
                ? Center(
                    child: Text(
                      _records.isEmpty
                          ? 'No health records yet. Tap "Add Entry" to start.'
                          : 'No records match your search or filter.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    record.targetType == 'Group'
                                        ? Icons.groups_outlined
                                        : Icons.pets_outlined,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      record.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    formatDate(record.date),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                record.targetType,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: colorScheme.primary),
                              ),
                              const SizedBox(height: 8),
                              Text(record.observation),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  ActionChip(
                                    avatar: Icon(
                                      record.followUpNeeded
                                          ? Icons.flag
                                          : Icons.outlined_flag,
                                      size: 18,
                                      color: record.followUpNeeded
                                          ? Colors.orange.shade900
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                    backgroundColor: record.followUpNeeded
                                        ? Colors.orange.shade100
                                        : null,
                                    label: Text(
                                      record.followUpNeeded
                                          ? 'Follow-up Needed'
                                          : 'Mark Follow-up',
                                      style: TextStyle(
                                        color: record.followUpNeeded
                                            ? Colors.orange.shade900
                                            : null,
                                      ),
                                    ),
                                    onPressed: () => _toggleFollowUp(record.id),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Delete record',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteRecord(record),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AddRecordSheet extends StatefulWidget {
  const _AddRecordSheet();

  @override
  State<_AddRecordSheet> createState() => _AddRecordSheetState();
}

class _AddRecordSheetState extends State<_AddRecordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _observationController = TextEditingController();

  String _targetType = 'Animal';
  DateTime _selectedDate = DateTime.now();
  bool _followUpNeeded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _observationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final record = HealthRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      targetType: _targetType,
      observation: _observationController.text.trim(),
      date: _selectedDate,
      followUpNeeded: _followUpNeeded,
    );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + bottomInset),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New Health Observation',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Animal',
                    label: Text('Animal'),
                    icon: Icon(Icons.pets_outlined),
                  ),
                  ButtonSegment(
                    value: 'Group',
                    label: Text('Group'),
                    icon: Icon(Icons.groups_outlined),
                  ),
                ],
                selected: {_targetType},
                onSelectionChanged: (selection) {
                  setState(() => _targetType = selection.first);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: _targetType == 'Animal'
                      ? 'Animal Name / Tag ID'
                      : 'Group / Pen Name',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a name or ID'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _observationController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Health Observation',
                  hintText: 'e.g., Coughing, limping, reduced appetite...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter an observation'
                    : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${formatDate(_selectedDate)}'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Follow-up needed'),
                value: _followUpNeeded,
                onChanged: (value) => setState(() => _followUpNeeded = value),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Observation'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
