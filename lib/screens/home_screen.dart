import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/app_theme.dart';
import '../widgets/task_card.dart';
import '../widgets/app_drawer.dart';
import 'add_task_screen.dart';
import 'detail_task_screen.dart';

enum FilterType { semua, belumSelesai, selesai }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  FilterType _selectedFilter = FilterType.semua;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Task> _tasks = [
    Task(
      id: '1',
      judul: 'Tugas Pemrograman Flutter',
      deskripsi:
          'Membuat aplikasi Reminder Tugas menggunakan Flutter. Fitur meliputi tambah tugas, detail tugas, dan pengingat deadline.',
      deadline: DateTime(2026, 5, 25, 23, 59),
      prioritas: Priority.tinggi,
      status: TaskStatus.belumSelesai,
    ),
    Task(
      id: '2',
      judul: 'Tugas Basis Data',
      deskripsi: 'Membuat ERD dan normalisasi',
      deadline: DateTime(2026, 5, 20, 23, 59),
      prioritas: Priority.sedang,
      status: TaskStatus.selesai,
    ),
    Task(
      id: '3',
      judul: 'Tugas Jaringan Komputer',
      deskripsi: 'Membuat laporan topologi jaringan',
      deadline: DateTime(2026, 5, 30, 23, 59),
      prioritas: Priority.rendah,
      status: TaskStatus.belumSelesai,
    ),
    Task(
      id: '4',
      judul: 'Tugas UI/UX',
      deskripsi: 'Membuat desain aplikasi mobile',
      deadline: DateTime(2026, 5, 18, 23, 59),
      prioritas: Priority.sedang,
      status: TaskStatus.selesai,
    ),
  ];

  List<Task> get _filteredTasks {
    List<Task> filtered = _tasks;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (t) =>
                t.judul.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                t.deskripsi.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    switch (_selectedFilter) {
      case FilterType.belumSelesai:
        return filtered
            .where((t) => t.status == TaskStatus.belumSelesai)
            .toList();
      case FilterType.selesai:
        return filtered.where((t) => t.status == TaskStatus.selesai).toList();
      case FilterType.semua:
        return filtered;
    }
  }

  int get _pendingCount =>
      _tasks.where((t) => t.status == TaskStatus.belumSelesai).length;

  Task? get _nextDeadlineTask {
    final pending = _tasks
        .where((t) => t.status == TaskStatus.belumSelesai)
        .toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => a.deadline.compareTo(b.deadline));
    return pending.first;
  }

  int get _urgentDeadlineCount {
    final now = DateTime.now();
    return _tasks.where((t) {
      final remaining = t.deadline.difference(now);
      return t.status == TaskStatus.belumSelesai &&
          remaining > Duration.zero &&
          remaining <= const Duration(hours: 24);
    }).length;
  }

  void _navigateToAddTask() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (newTask != null) {
      setState(() => _tasks.insert(0, newTask));
    }
  }

  void _navigateToDetail(Task task) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => DetailTaskScreen(task: task)),
    );
    if (result != null) {
      setState(() {
        if (result['action'] == 'delete') {
          _tasks.removeWhere((t) => t.id == task.id);
        } else if (result['action'] == 'update') {
          final idx = _tasks.indexWhere((t) => t.id == task.id);
          if (idx != -1) _tasks[idx] = result['task'];
        }
      });
    }
  }

  void _toggleTaskStatus(Task task) {
    setState(() => task.toggleStatus());
  }

  void _showDrawerMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: AppDrawer(
        onSemuaTugas: () {
          Navigator.pop(context);
          setState(() => _selectedFilter = FilterType.semua);
          _showDrawerMessage('Menampilkan semua tugas');
        },
        onBelumSelesai: () {
          Navigator.pop(context);
          setState(() => _selectedFilter = FilterType.belumSelesai);
          _showDrawerMessage('Menampilkan tugas yang belum selesai');
        },
        onTugasSelesai: () {
          Navigator.pop(context);
          setState(() => _selectedFilter = FilterType.selesai);
          _showDrawerMessage('Menampilkan tugas yang selesai');
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
              )
            : Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'Menu',
                  color: AppColors.primary,
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Cari tugas...',
                  hintStyle: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : const Text('Reminder Tugas'),
        centerTitle: !_isSearching,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.primary,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Halo, Mahasiswa!',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _pendingCount > 0
                              ? 'Kamu punya $_pendingCount tugas yang belum selesai'
                              : 'Semua tugas sudah selesai! 🎉',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    _buildProgressBadge(),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildStatChip('${_tasks.length}', 'Total'),
                    const SizedBox(width: 10),
                    _buildStatChip('$_pendingCount', 'Pending'),
                    const SizedBox(width: 10),
                    _buildStatChip(
                      '${_tasks.length - _pendingCount}',
                      'Selesai',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_nextDeadlineTask != null)
                  _buildDeadlineReminder(_nextDeadlineTask!),
              ],
            ),
          ),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua', FilterType.semua),
                  const SizedBox(width: 8),
                  _buildFilterChip('Belum Selesai', FilterType.belumSelesai),
                  const SizedBox(width: 8),
                  _buildFilterChip('Selesai', FilterType.selesai),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filteredTasks.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: _filteredTasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final task = _filteredTasks[i];
                      return TaskCard(
                        task: task,
                        onTap: () => _navigateToDetail(task),
                        onToggle: () => _toggleTaskStatus(task),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.gradientStart, AppColors.gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _navigateToAddTask,
            borderRadius: BorderRadius.circular(30),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Icon(Icons.add_rounded, size: 28, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBadge() {
    final total = _tasks.length;
    final done = _tasks.length - _pendingCount;
    final progress = total == 0 ? 0.0 : done / total;

    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.2),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.white.withValues(alpha: 0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          Text(
            '${(progress * 100).toInt()}%',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlineReminder(Task task) {
    final remaining = task.deadline.difference(DateTime.now());
    final isUrgent = remaining <= const Duration(hours: 24);
    final urgentCount = _urgentDeadlineCount;
    final title = urgentCount > 1
        ? '$urgentCount tugas deadline hari ini'
        : urgentCount == 1
            ? '1 tugas deadline hari ini'
            : 'Deadline terdekat';
    final subtitle = 'Tugas "${task.judul}" ${task.dueSoonLabel}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.danger.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent ? AppColors.danger.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.24),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUrgent ? AppColors.danger.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isUrgent ? Icons.warning_amber_rounded : Icons.access_time_rounded,
              color: isUrgent ? AppColors.danger : AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isUrgent ? AppColors.danger : Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isUrgent ? AppColors.danger : Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, FilterType type) {
    final isSelected = _selectedFilter == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : AppColors.chipUnselected,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tidak ada tugas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan tugas baru dengan\nmenekan tombol + di bawah',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}