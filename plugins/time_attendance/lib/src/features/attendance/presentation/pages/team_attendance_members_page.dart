import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/team/team_attendance.dart';
import '../cubits/team_attendance_cubit.dart';
import '../widgets/team/team_attendance_member_row.dart';

class TeamAttendanceMembersPage extends StatefulWidget {
  const TeamAttendanceMembersPage({
    super.key,
    required this.followUpOnly,
    required this.onMemberTap,
  });

  final bool followUpOnly;
  final ValueChanged<EmployeeIdentity> onMemberTap;

  @override
  State<TeamAttendanceMembersPage> createState() =>
      _TeamAttendanceMembersPageState();
}

class _TeamAttendanceMembersPageState extends State<TeamAttendanceMembersPage> {
  final _search = TextEditingController();
  TeamFollowUpType? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final cubit = context.read<TeamAttendanceCubit>();
    return Scaffold(
      appBar: AppTopBar(
        title: widget.followUpOnly
            ? strings.attendanceNeedFollowUp
            : strings.attendanceTeamMembers,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppTextFormField(
              controller: _search,
              label: strings.attendanceSearchEmployee,
              hint: strings.attendanceSearchEmployee,
              labelVisible: false,
              prefixIcon: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (widget.followUpOnly)
            SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    AppFilterChip(
                      label: strings.attendanceAll,
                      selected: _filter == null,
                      onPressed: () => setState(() => _filter = null),
                    ),
                    for (final type in TeamFollowUpType.values)
                      AppFilterChip(
                        label: teamFollowUpLabel(type, strings),
                        selected: _filter == type,
                        onPressed: () => setState(() => _filter = type),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child:
                BlocBuilder<
                  TeamAttendanceCubit,
                  Result<TeamAttendanceSnapshot>?
                >(
                  builder: (context, state) => switch (state) {
                    null => const Center(
                      child: AppSkeleton(
                        child: AppCard(
                          child: SizedBox(height: 180, width: 280),
                        ),
                      ),
                    ),
                    FailureResult(:final failure) => AppErrorView(
                      message: failure.localizedMessage(
                        AppLocalizations.of(context),
                      ),
                      actionLabel: AppLocalizations.of(context).retry,
                      onAction: cubit.load,
                    ),
                    Success(:final data) => _members(context, data, cubit),
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _members(
    BuildContext context,
    TeamAttendanceSnapshot snapshot,
    TeamAttendanceCubit cubit,
  ) {
    final strings = TimeAttendanceLocalizations.of(context);
    final source = widget.followUpOnly
        ? snapshot.followUpMembers
        : snapshot.members;
    final search = _search.text.trim().toLowerCase();
    final members = source
        .where(
          (member) =>
              member.employee.name.toLowerCase().contains(search) &&
              (_filter == null ||
                  member.followUps(snapshot.now).contains(_filter)),
        )
        .toList();
    final memberList = SliverList.separated(
      itemCount: members.length,
      separatorBuilder: (_, _) => widget.followUpOnly
          ? Divider(height: 1, color: context.appColors.border)
          : const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, index) {
        final member = members[index];
        final row = TeamAttendanceMemberRow(
          member: member,
          now: snapshot.now,
          onTap: () => widget.onMemberTap(member.employee),
          padding: widget.followUpOnly
              ? const EdgeInsets.symmetric(vertical: AppSpacing.sm)
              : const EdgeInsets.all(AppSpacing.md),
        );
        return widget.followUpOnly
            ? row
            : AppCard(padding: EdgeInsets.zero, child: row);
      },
    );
    return RefreshIndicator(
      onRefresh: cubit.load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (members.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyView(
                title: source.isEmpty
                    ? (widget.followUpOnly
                          ? strings.attendanceNoFollowUp
                          : strings.attendanceNoTeamMembers)
                    : strings.attendanceNoMatchingMembers,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: widget.followUpOnly
                  ? AppSliverCard(sliver: memberList)
                  : memberList,
            ),
        ],
      ),
    );
  }
}
