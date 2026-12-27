import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/exceptions/api_exception.dart';
import '../../profile/screens/profile_screen.dart';
import '../model/transport_request.dart';
import '../repository/transport_repository.dart';
import 'transport_screen.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});
  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  late final repository = context.read<TransportRepository>();
  List<TransportRequest> trips = [];
  Timer? timer;
  bool loading = false;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 6), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    try {
      final rows = <TransportRequest>[];
      for (int page = 1; mounted; page++) {
        final result = await repository.fetchRequests(page);
        rows.addAll(result.results);
        if (!result.hasMore) break;
      }
      if (mounted) {
        setState(() {
          trips = rows;
          error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      loading = false;
    }
  }

  Future<void> advance(TransportRequest trip, String status) async {
    String? reason;
    if (status == 'rejected') {
      String input = '';
      reason = await showDialog<String>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: const Text('Причина отказа'),
            content: TextField(
              autofocus: true,
              onChanged: (s) => update(() => input = s.trim()),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Назад'),
              ),
              FilledButton(
                onPressed: input.isEmpty
                    ? null
                    : () => Navigator.pop(context, input),
                child: const Text('Отклонить'),
              ),
            ],
          ),
        ),
      );
      if (reason == null || !mounted) return;
    }
    setState(() => saving = true);
    try {
      await repository.advance(trip.id, status, reason: reason);
      await refresh();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  static const next = {
    'requested': ('confirmed', 'Принять'),
    'confirmed': ('picked_up', 'Забрал питомца'),
    'picked_up': ('at_clinic', 'Доставил в клинику'),
    'at_clinic': ('returned', 'Вернул домой'),
  };
  int group(TransportRequest t) => t.status == 'requested'
      ? 0
      : next.containsKey(t.status)
      ? 1
      : 2;

  Widget section(int index) {
    final rows = trips.where((t) => group(t) == index).toList();
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (error != null) Text(error!),
          if (rows.isEmpty) Text(loading ? 'Загрузка…' : 'Нет заявок'),
          for (final t in rows) ...[
            TransportCard(request: t),
            if (next.containsKey(t.status))
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () => advance(t, next[t.status]!.$1),
                    child: Text(next[t.status]!.$2),
                  ),
                  if (index == 0)
                    OutlinedButton(
                      onPressed: saving ? null : () => advance(t, 'rejected'),
                      child: const Text('Отклонить'),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 5,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Кабинет водителя'),
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'Новые заявки'),
            Tab(text: 'Активные поездки'),
            Tab(text: 'История'),
            Tab(text: 'Автомобиль'),
            Tab(text: 'Аккаунт'),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          for (int i = 0; i < 3; i++) section(i),
          const DriverProfile(),
          const ProfileScreen(),
        ],
      ),
    ),
  );
}

class DriverProfile extends StatefulWidget {
  const DriverProfile({super.key});
  @override
  State<DriverProfile> createState() => _DriverProfileState();
}

class _DriverProfileState extends State<DriverProfile>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  late final repo = context.read<TransportRepository>();
  final form = GlobalKey<FormState>();
  final data = <String, dynamic>{};
  bool ready = false, accept = false, busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final profile = await repo.profile();
      if (mounted) {
        setState(() {
          data
            ..addAll(profile)
            ..remove('id');
          accept = data['accepting_requests'] == true;
          ready = true;
          message = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => message = e.message);
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() => busy = true);
    try {
      await repo.saveProfile({...data, 'accepting_requests': accept});
      if (mounted) setState(() => message = 'Профиль сохранён');
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => message = [
            e.message,
            ...e.fieldErrors.values.expand((v) => v),
          ].join(' '),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (!ready) {
      return Center(
        child: message == null
            ? const CircularProgressIndicator()
            : TextButton(onPressed: load, child: Text('$message · Повторить')),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: form,
        child: Column(
          children: [
            for (final entry in const {
              'first_name': 'Имя',
              'last_name': 'Фамилия',
              'phone': 'Телефон',
              'vehicle_model': 'Марка и модель',
              'vehicle_color': 'Цвет',
              'license_plate': 'Госномер',
            }.entries)
              TextFormField(
                initialValue: data[entry.key] as String?,
                enabled: !busy,
                decoration: InputDecoration(labelText: entry.value),
                validator: (s) => s!.trim().isEmpty ? 'Заполните поле' : null,
                onSaved: (s) => data[entry.key] = s!.trim(),
              ),
            SwitchListTile(
              title: const Text('Принимать новые заявки'),
              value: accept,
              onChanged: busy ? null : (v) => setState(() => accept = v),
            ),
            if (message != null) Text(message!),
            FilledButton(
              onPressed: busy ? null : save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
