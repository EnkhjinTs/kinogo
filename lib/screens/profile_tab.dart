import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../common.dart';
import '../models/movie.dart';
import '../models/rental.dart';
import '../services/history_service.dart';
import 'login_form.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.user,
    required this.planExpiry,
    required this.rentals,
    required this.onOpenMovie,
  });

  final User? user;
  final DateTime? planExpiry;
  final List<Rental> rentals;
  final void Function(Movie) onOpenMovie;

  @override
  Widget build(BuildContext context) {
    final user = this.user;
    if (user == null) return const LoginForm();

    final plan = planExpiry;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(user.email ?? 'KinoGo хэрэглэгч'),
          subtitle: Text(
            plan != null
                ? 'Демо багц · ${dateLabel(plan)} хүртэл'
                : 'Идэвхтэй багц байхгүй',
          ),
        ),
        const SizedBox(height: 16),
        heading(context, 'Демо түрээс'),
        if (rentals.isEmpty)
          const ListTile(title: Text('Идэвхтэй түрээс байхгүй.')),
        for (final rental in rentals)
          ListTile(
            title: Text(rental.movie.title),
            subtitle: Text('${dateLabel(rental.until)} хүртэл'),
            onTap: () => onOpenMovie(rental.movie),
          ),
        const SizedBox(height: 16),
        heading(context, 'Үзсэн киноны түүх'),
        WatchedHistory(key: ValueKey(user.uid), uid: user.uid),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () async {
            try {
              await FirebaseAuth.instance.signOut();
            } on FirebaseAuthException {
              if (context.mounted) notify(context, 'Гарахад алдаа гарлаа.');
            }
          },
          child: const Text('Гарах'),
        ),
      ],
    );
  }
}

class WatchedHistory extends StatefulWidget {
  const WatchedHistory({super.key, required this.uid});

  final String uid;

  @override
  State<WatchedHistory> createState() => _WatchedHistoryState();
}

class _WatchedHistoryState extends State<WatchedHistory> {
  late final _service = HistoryService(widget.uid);
  late final _stream = _service.watch();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ListTile(
            title: Text('Түүхийг уншиж чадсангүй. Firestore Rules-ээ шалгана уу.'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final entries = snapshot.data!.docs;
        if (entries.isEmpty) {
          return const ListTile(
            title: Text('Үзсэн гэж тэмдэглэсэн кино энд харагдана.'),
          );
        }

        return Column(
          children: [
            for (final entry in entries)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(entry.data()['title']?.toString() ?? 'Кино'),
                subtitle: Text(
                  entry.data()['watchedAt'] is Timestamp
                      ? dateLabel(
                          (entry.data()['watchedAt'] as Timestamp).toDate(),
                        )
                      : 'Хадгалж байна…',
                ),
                trailing: IconButton(
                  tooltip: 'Түүхээс хасах',
                  icon: const Icon(Icons.close),
                  onPressed: () => _service.remove(entry.id),
                ),
              ),
          ],
        );
      },
    );
  }
}
