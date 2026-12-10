import 'package:flutter/material.dart';
import 'package:partidos14/features/match_detail/application/get_match_detail_by_id_usecase.dart';
import 'package:partidos14/features/match_detail/presentation/pages/match_detail_page.dart';
import 'package:partidos14/features/matches/application/get_matches_by_date_usecase.dart';
import 'package:partidos14/features/matches/domain/entities/league_matches_group.dart';
import 'package:partidos14/features/matches/domain/entities/match_summary.dart';
import 'package:partidos14/features/matches/presentation/widgets/date_selector_bar.dart';
import 'package:partidos14/features/matches/presentation/widgets/league_matches_section.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/failures.dart';
import 'package:partidos14/shared/utils/date_formatter.dart';
import 'package:partidos14/shared/widgets/api_error_view.dart';
import 'package:partidos14/shared/widgets/empty_state_view.dart';
import 'package:partidos14/shared/widgets/loading_view.dart';

/// Pantalla principal que carga automáticamente los partidos del día actual
/// agrupados por liga usando [FutureBuilder] y permite consultar otras fechas
/// dentro de un rango de ±30 días mediante un [DatePicker].
class MatchesPage extends StatefulWidget {
  const MatchesPage({
    super.key,
    required this.getMatchesByDateUseCase,
    required this.getMatchDetailByIdUseCase,
  });

  final GetMatchesByDateUseCase getMatchesByDateUseCase;
  final GetMatchDetailByIdUseCase getMatchDetailByIdUseCase;

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  static const int _maxDayOffset = 30;

  late DateTime _selectedDate;
  late Future<List<LeagueMatchesGroup>> _matchesFuture;

  DateTime get _today => DateFormatter.dateOnly(DateTime.now());
  DateTime get _minSelectableDate =>
      _today.subtract(const Duration(days: _maxDayOffset));
  DateTime get _maxSelectableDate =>
      _today.add(const Duration(days: _maxDayOffset));

  @override
  void initState() {
    super.initState();
    _selectedDate = _today;
    _matchesFuture = widget.getMatchesByDateUseCase(_selectedDate);
  }

  void _selectDate(DateTime date) {
    final normalized = DateFormatter.dateOnly(date);
    if (DateFormatter.isSameDay(normalized, _selectedDate)) return;

    setState(() {
      _selectedDate = normalized;
      _matchesFuture = widget.getMatchesByDateUseCase(_selectedDate);
    });
  }

  void _reload() {
    setState(() {
      _matchesFuture = widget.getMatchesByDateUseCase(_selectedDate);
    });
  }

  Future<void> _onPullToRefresh() async {
    final refreshedFuture = widget.getMatchesByDateUseCase(_selectedDate);
    setState(() {
      _matchesFuture = refreshedFuture;
    });
    try {
      await refreshedFuture;
    } catch (_) {
      // El error ya es manejado y mostrado por FutureBuilder.
    }
  }

  Future<void> _openDatePicker() async {
    final today = _today;
    final firstDate = _minSelectableDate;
    final lastDate = _maxSelectableDate;

    DateTime initialDate = _selectedDate;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: today,
      helpText: 'Selecciona una fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    // Escenario 4: Si el usuario cierra sin confirmar, se mantiene la fecha y lista actuales.
    if (pickedDate == null || !mounted) return;

    // Escenario 1 y 2: Nueva consulta a la API con la fecha seleccionada.
    _selectDate(pickedDate);
  }

  void _openMatchDetail(MatchSummary match) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailPage(
          matchId: match.id,
          getMatchDetailByIdUseCase: widget.getMatchDetailByIdUseCase,
        ),
      ),
    );
  }

  Failure _asFailure(Object? error) {
    if (error is Failure) return error;
    return Failure(
      type: ApiErrorType.unknown,
      userMessage: 'Ocurrió un error inesperado al consultar los partidos.',
      technicalMessage: error?.toString() ?? 'Error desconocido',
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final readableDate = DateFormatter.toReadableDate(_selectedDate);
    final isToday = DateFormatter.isSameDay(_selectedDate, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(isToday ? 'Partidos de hoy' : 'Partidos'),
        actions: [
          IconButton(
            tooltip: 'Seleccionar fecha',
            onPressed: _openDatePicker,
            icon: const Icon(Icons.calendar_month_rounded),
          ),
          IconButton(
            tooltip: 'Actualizar partidos',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          DateSelectorBar(
            selectedDate: _selectedDate,
            today: today,
            onPickDate: _openDatePicker,
          ),
          Expanded(
            child: FutureBuilder<List<LeagueMatchesGroup>>(
              future: _matchesFuture,
              builder: (context, snapshot) {
                // Escenario: La aplicación está cargando
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }

                // Escenario: La API no responde o devuelve error
                if (snapshot.hasError) {
                  return ApiErrorView(
                    failure: _asFailure(snapshot.error),
                    onRetry: _reload,
                  );
                }

                final groups = snapshot.data ?? const <LeagueMatchesGroup>[];

                // Escenario: No hay partidos programados para la fecha consultada
                if (groups.isEmpty) {
                  return EmptyStateView(
                    title: 'No hay partidos programados en esta fecha',
                    message:
                        'No se encontraron encuentros para el $readableDate en ninguna liga disponible.',
                    onRefresh: _reload,
                  );
                }

                // Escenario: Hay partidos programados agrupados por liga
                return RefreshIndicator(
                  onRefresh: _onPullToRefresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      return LeagueMatchesSection(
                        group: groups[index],
                        onMatchTap: _openMatchDetail,
                      );
                    },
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
