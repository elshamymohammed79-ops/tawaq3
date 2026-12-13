import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/app_toast_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/team.dart';
import '../cubit/matchday_cubit.dart';
import '../cubit/matchday_state.dart';
import '../widgets/matchday_header.dart';
import '../widgets/matchday_sections.dart';
import '../widgets/phone_frame.dart';
import '../../../prediction/presentation/models/prediction_view_data.dart';

class MatchdayScreen extends StatelessWidget {
  const MatchdayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<MatchdayCubit, MatchdayState>(
      listener: (context, state) {
        if (state is MatchdayLoading) {
          context.push(
            '/prediction/loading',
            extra: MatchupViewData(
              homeTeam: state.homeTeam,
              awayTeam: state.awayTeam,
            ),
          );
        } else if (state is MatchdayPredictionSuccess) {
          context.go(
            '/prediction/result',
            extra: PredictionViewData(
              result: state.result,
              homeTeam: state.homeTeam,
              awayTeam: state.awayTeam,
            ),
          );
        } else if (state is MatchdayPredictionFailure) {
          AppToastService.instance.showError(
            context: context,
            title: 'Prediction failed',
            message: state.message,
          );
          context.go('/prediction/failed', extra: state.message);
        }
      },
      child: PhoneFrame(
        child: BlocBuilder<MatchdayCubit, MatchdayState>(
          builder: (context, state) {
            final ready = state is MatchdayReady ? state : null;
            final homeTeam = ready?.homeTeam;
            final awayTeam = ready?.awayTeam;
            final hasFixture = homeTeam != null && awayTeam != null;

            return Column(
              children: [
                const MatchdayHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('MATCH ANALYSIS', style: AppTextStyles.eyebrow),
                        const SizedBox(height: 5),
                        const Text(
                          'PICK YOUR FIXTURE',
                          style: AppTextStyles.display,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose home and away teams, then let the model call it.',
                          style: AppTextStyles.body.copyWith(height: 1.4),
                        ),
                        const SizedBox(height: 18),
                        if (hasFixture)
                          PitchSelectionCard(
                            homeTeam: homeTeam,
                            awayTeam: awayTeam,
                            onSwap: context.read<MatchdayCubit>().swapTeams,
                            onSelectHome: () =>
                                _openTeamPicker(context, isHome: true),
                            onSelectAway: () =>
                                _openTeamPicker(context, isHome: false),
                          )
                        else
                          _EmptyFixtureCard(
                            homeTeam: homeTeam,
                            awayTeam: awayTeam,
                            onSelectHome: () =>
                                _openTeamPicker(context, isHome: true),
                            onSelectAway: () =>
                                _openTeamPicker(context, isHome: false),
                          ),
                        if (hasFixture) ...[
                          const SizedBox(height: 18),
                          FormGuide(
                            homeTeam: homeTeam,
                            awayTeam: awayTeam,
                            homeForm: ready!.homeForm!,
                            awayForm: ready.awayForm!,
                          ),
                          const SizedBox(height: 18),
                          SeasonStatistics(
                            homeTeam: homeTeam,
                            awayTeam: awayTeam,
                            homeStats: ready.homeStatistics!,
                            awayStats: ready.awayStatistics!,
                          ),
                          const SizedBox(height: 18),
                          HeadToHead(
                            homeTeam: homeTeam,
                            awayTeam: awayTeam,
                            summary: ready.headToHead,
                          ),
                        ],
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: !hasFixture
                              ? null
                              : context.read<MatchdayCubit>().predictMatch,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('PREDICT MATCH'),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const HomeIndicator(),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openTeamPicker(
    BuildContext context, {
    required bool isHome,
  }) async {
    final cubit = context.read<MatchdayCubit>();
    final current = cubit.state;
    if (current is! MatchdayReady) return;
    final currentTeam = isHome ? current.homeTeam : current.awayTeam;
    final unavailableTeam = isHome ? current.awayTeam : current.homeTeam;
    final selectedTeam = await showModalBottomSheet<Team>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return _TeamPickerSheet(
          teams: cubit.getTeams(),
          selectedTeam: currentTeam,
          unavailableTeam: unavailableTeam,
          sideLabel: isHome ? 'HOME TEAM' : 'AWAY TEAM',
        );
      },
    );
    if (selectedTeam != null && context.mounted) {
      await _selectTeam(context, cubit, selectedTeam, isHome: isHome);
    }
  }

  Future<void> _selectTeam(
    BuildContext context,
    MatchdayCubit cubit,
    Team team, {
    required bool isHome,
  }) async {
    try {
      if (isHome) {
        await cubit.selectHomeTeam(team);
      } else {
        await cubit.selectAwayTeam(team);
      }
    } catch (error) {
      if (!context.mounted) return;
      AppToastService.instance.showError(
        context: context,
        title: 'Could not load team details',
        message: error.toString(),
      );
    }
  }
}

class _EmptyFixtureCard extends StatelessWidget {
  const _EmptyFixtureCard({
    required this.homeTeam,
    required this.awayTeam,
    required this.onSelectHome,
    required this.onSelectAway,
  });

  final Team? homeTeam;
  final Team? awayTeam;
  final VoidCallback onSelectHome;
  final VoidCallback onSelectAway;

  @override
  Widget build(BuildContext context) {
    final noTeamsSelected = homeTeam == null && awayTeam == null;
    final missingSide = homeTeam == null ? 'home' : 'away';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SelectableTeam(
                  team: homeTeam,
                  label: 'HOME',
                  onTap: onSelectHome,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('VS', style: AppTextStyles.sectionTitle),
              ),
              Expanded(
                child: _SelectableTeam(
                  team: awayTeam,
                  label: 'AWAY',
                  onTap: onSelectAway,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            noTeamsSelected
                ? 'PICK TWO TEAMS TO KICK OFF'
                : 'ONE TEAM SELECTED',
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Text(
            noTeamsSelected
                ? 'Select a home and an away team to see form, season stats and head-to-head.'
                : 'Now choose the $missingSide team to compare.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _SelectableTeam extends StatelessWidget {
  const _SelectableTeam({
    required this.team,
    required this.label,
    required this.onTap,
  });

  final Team? team;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: team == null
                      ? AppColors.textSecondary.withValues(alpha: 0.55)
                      : AppColors.textPrimary,
                  width: 1.5,
                ),
              ),
              child: Text(
                team?.shortName ?? '?',
                style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
              ),
            ),
            const SizedBox(height: 5),
            Text(label, style: AppTextStyles.eyebrow.copyWith(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              team?.name ?? 'Choose team',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyStrong,
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamPickerSheet extends StatefulWidget {
  const _TeamPickerSheet({
    required this.teams,
    required this.selectedTeam,
    required this.unavailableTeam,
    required this.sideLabel,
  });

  final Future<List<Team>> teams;
  final Team? selectedTeam;
  final Team? unavailableTeam;
  final String sideLabel;

  @override
  State<_TeamPickerSheet> createState() => _TeamPickerSheetState();
}

class _TeamPickerSheetState extends State<_TeamPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Team>>(
        future: widget.teams,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Teams could not be loaded.\n${snapshot.error}',
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
            );
          }
          if (!snapshot.hasData) {
            return const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final allTeams = List<Team>.of(snapshot.data!)
            ..sort((first, second) => first.name.compareTo(second.name));
          final filteredTeams = allTeams
              .where((team) => team.name.toLowerCase().contains(_query))
              .toList(growable: false);

          if (allTeams.isEmpty) {
            return const SizedBox(
              height: 180,
              child: Center(
                child: Text(
                  'No teams are currently available.',
                  style: AppTextStyles.body,
                ),
              ),
            );
          }

          return SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('STATES', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 5),
                      Text(
                        'TEAM DROPDOWN',
                        style: AppTextStyles.display.copyWith(fontSize: 30),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Searchable, sorted A–Z. The other side’s pick is disabled.',
                        style: AppTextStyles.body.copyWith(height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      _SelectedTeamTile(
                        team: widget.selectedTeam,
                        sideLabel: widget.sideLabel,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextField(
                            key: const ValueKey('team-search'),
                            controller: _searchController,
                            onChanged: (value) => setState(
                              () => _query = value.trim().toLowerCase(),
                            ),
                            style: AppTextStyles.bodyStrong,
                            decoration: InputDecoration(
                              hintText: 'Search teams',
                              hintStyle: AppTextStyles.body.copyWith(
                                fontSize: 16,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                              ),
                              filled: true,
                              fillColor: AppColors.background,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: filteredTeams.isEmpty
                              ? Center(
                                  child: Text(
                                    'No teams match your search.',
                                    style: AppTextStyles.body,
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  itemCount: filteredTeams.length,
                                  itemBuilder: (context, index) {
                                    final team = filteredTeams[index];
                                    final isSelected =
                                        team.id == widget.selectedTeam?.id;
                                    final isUnavailable =
                                        team.id == widget.unavailableTeam?.id;
                                    return _TeamPickerRow(
                                      team: team,
                                      isSelected: isSelected,
                                      isUnavailable: isUnavailable,
                                      onTap: isUnavailable
                                          ? null
                                          : () =>
                                                Navigator.of(context).pop(team),
                                    );
                                  },
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${allTeams.length} teams in dataset · sorted A–Z',
                              style: AppTextStyles.body.copyWith(fontSize: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SelectedTeamTile extends StatelessWidget {
  const _SelectedTeamTile({required this.team, required this.sideLabel});

  final Team? team;
  final String sideLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.textPrimary),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _TeamAbbreviationBadge(team: team, selected: team != null),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sideLabel,
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  team?.name.toUpperCase() ?? 'CHOOSE A TEAM',
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 19),
                ),
              ],
            ),
          ),
          const Icon(Icons.keyboard_arrow_up_rounded, size: 25),
        ],
      ),
    );
  }
}

class _TeamPickerRow extends StatelessWidget {
  const _TeamPickerRow({
    required this.team,
    required this.isSelected,
    required this.isUnavailable,
    required this.onTap,
  });

  final Team team;
  final bool isSelected;
  final bool isUnavailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isUnavailable
        ? AppColors.textSecondary.withValues(alpha: 0.65)
        : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppColors.surfaceRaised : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          onTap: onTap,
          leading: _TeamAbbreviationBadge(
            team: team,
            selected: isSelected,
            disabled: isUnavailable,
          ),
          title: Text(
            team.name,
            style: AppTextStyles.bodyStrong.copyWith(
              color: foreground,
              fontSize: 15,
            ),
          ),
          trailing: isSelected
              ? Text('SELECTED', style: AppTextStyles.eyebrow)
              : isUnavailable
              ? Text(
                  'OTHER TEAM',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _TeamAbbreviationBadge extends StatelessWidget {
  const _TeamAbbreviationBadge({
    required this.team,
    this.selected = false,
    this.disabled = false,
  });

  final Team? team;
  final bool selected;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.background : AppColors.surface,
        border: Border.all(
          color: disabled
              ? AppColors.textSecondary.withValues(alpha: 0.5)
              : AppColors.border,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        team?.shortName ?? '?',
        style: AppTextStyles.sectionTitle.copyWith(
          fontSize: 15,
          color: disabled ? AppColors.textSecondary : AppColors.textPrimary,
        ),
      ),
    );
  }
}
