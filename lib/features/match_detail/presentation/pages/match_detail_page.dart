import 'package:flutter/material.dart';
import 'package:partidos14/features/match_detail/application/get_match_detail_by_id_usecase.dart';
import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';
import 'package:partidos14/features/match_detail/presentation/widgets/match_scoreboard.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/failures.dart';
import 'package:partidos14/shared/utils/date_formatter.dart';
import 'package:partidos14/shared/widgets/api_error_view.dart';
import 'package:partidos14/shared/widgets/loading_view.dart';

/// Pantalla de detalle de un partido consultado por ID usando [FutureBuilder].
class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.getMatchDetailByIdUseCase,
  });

  final int matchId;
  final GetMatchDetailByIdUseCase getMatchDetailByIdUseCase;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late Future<MatchDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.getMatchDetailByIdUseCase(widget.matchId);
  }

  void _reload() {
    setState(() {
      _detailFuture = widget.getMatchDetailByIdUseCase(widget.matchId);
    });
  }

  Failure _asFailure(Object? error) {
    if (error is Failure) return error;
    return Failure(
      type: ApiErrorType.unknown,
      userMessage: 'Ocurrió un error inesperado al cargar el detalle del partido.',
      technicalMessage: error?.toString() ?? 'Error desconocido',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del partido'),
      ),
      body: FutureBuilder<MatchDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            return ApiErrorView(
              failure: _asFailure(snapshot.error),
              onRetry: _reload,
            );
          }

          final detail = snapshot.data;
          if (detail == null) {
            return ApiErrorView(
              failure: const Failure(
                type: ApiErrorType.invalidResponse,
                userMessage: 'No se encontró información para este partido.',
                technicalMessage: 'MatchDetail snapshot.data es null.',
              ),
              onRetry: _reload,
            );
          }

          final infoItems = _buildInfoItems(detail);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              MatchScoreboard(detail: detail),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (int i = 0; i < infoItems.length; i++) ...[
                      infoItems[i],
                      if (i < infoItems.length - 1)
                        const Divider(indent: 16, endIndent: 16),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildInfoItems(MatchDetail detail) {
    final localDate = DateFormatter.toReadableDate(detail.kickoffDateTime);
    final localTime = DateFormatter.toLocalTime(detail.kickoffDateTime);
    final matchday = detail.matchday;
    final venue = detail.venueDisplay;

    return <Widget>[
      _InfoRow(
        icon: Icons.emoji_events_outlined,
        label: 'Liga y país',
        value: '${detail.leagueName} · ${detail.leagueCountry}',
        leadingImageUrl: detail.leagueLogo,
      ),
      _InfoRow(
        icon: Icons.schedule_rounded,
        label: 'Fecha y hora local',
        value: '$localDate · $localTime',
        tabularValue: true,
      ),
      // Escenario 4: La jornada solo se renderiza si aplica (sin error ni espacio vacío).
      if (matchday != null)
        _InfoRow(
          icon: Icons.format_list_numbered_rounded,
          label: 'Jornada',
          value: matchday,
        ),
      // El estadio solo se renderiza si está disponible.
      if (venue != null)
        _InfoRow(
          icon: Icons.stadium_outlined,
          label: 'Estadio',
          value: venue,
        ),
    ];
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.leadingImageUrl,
    this.tabularValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? leadingImageUrl;
  final bool tabularValue;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: leadingImageUrl != null && leadingImageUrl!.isNotEmpty
                ? Image.network(
                    leadingImageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      icon,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  )
                : Icon(
                    icon,
                    size: 20,
                    color: colorScheme.primary,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: tabularValue
                        ? const [FontFeature.tabularFigures()]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
