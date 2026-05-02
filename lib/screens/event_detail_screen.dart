import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../core/models/models.dart';
import '../core/constants/constants.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // On garde une ref locale mise à jour après join/leave
  late Event _event;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
  }

  Future<void> _toggleParticipation() async {
    final provider = context.read<EventProvider>();

    if (_event.isParticipating) {
      await provider.leaveEvent(_event.id);
    } else {
      await provider.joinEvent(_event.id);
    }

    if (!mounted) return;

    // Récupérer l'event mis à jour depuis le provider
    final updated = context
        .read<EventProvider>()
        .events
        .firstWhere((e) => e.id == _event.id, orElse: () => _event);

    setState(() => _event = updated);

    final error = context.read<EventProvider>().errorMessage;
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      context.read<EventProvider>().clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final auth = context.watch<AuthProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    final dateStr = _event.date != null
        ? DateFormat('EEEE dd MMMM yyyy • HH:mm', 'fr_FR').format(_event.date!)
        : 'Date non définie';

    final isCreator = auth.user?.id == _event.creator.id;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          // AppBar avec dégradé
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _event.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primary,
                      primary.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.event_rounded,
                    size: 72,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Carte infos principales
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            text: dateStr,
                            color: primary,
                          ),
                          const Divider(height: 24),

                          // Créateur
                          _InfoRow(
                            icon: Icons.person_outline,
                            text:
                            '${AppStrings.createdBy} ${_event.creator.fullName}${isCreator ? ' (vous)' : ''}',
                            color: primary,
                          ),
                          const Divider(height: 24),

                          // Description
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.description_outlined,
                                  color: primary, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _event.description,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Bouton rejoindre/quitter (si pas créateur)
                  if (!isCreator)
                    ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : _toggleParticipation,
                      icon: provider.isLoading
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Icon(
                        _event.isParticipating
                            ? Icons.exit_to_app_rounded
                            : Icons.how_to_reg_rounded,
                      ),
                      label: Text(
                        _event.isParticipating
                            ? AppStrings.leaveButton
                            : AppStrings.joinButton,
                        style: const TextStyle(fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _event.isParticipating
                            ? Colors.red[400]
                            : primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Section participants
                  Row(
                    children: [
                      Text(
                        AppStrings.participantsTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_event.participantsCount}',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Liste participants
                  if (_event.participants.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Aucun participant pour le moment.',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ),
                    )
                  else
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _event.participants.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 72),
                        itemBuilder: (_, index) {
                          final p = _event.participants[index];
                          final isMe = auth.user?.id == p.id;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                              primary.withOpacity(isMe ? 1 : 0.15),
                              child: Text(
                                p.firstName[0].toUpperCase(),
                                style: TextStyle(
                                  color: isMe ? Colors.white : primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              '${p.fullName}${isMe ? ' (vous)' : ''}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              p.email,
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12),
                            ),
                            trailing: p.joinedAt != null
                                ? Text(
                              DateFormat('dd/MM', 'fr_FR')
                                  .format(p.joinedAt!),
                              style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 11),
                            )
                                : null,
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ),
      ],
    );
  }
}