import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/anatomy_manifest.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/body/body_view_controller.dart';
import '../../../core/models/member.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/body_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../body_format.dart';
import '../body_viewer_factory.dart';
import '../widgets/body_about_sheet.dart';
import '../widgets/body_info_pane.dart';
import '../widgets/body_layers_sheet.dart';
import '../widgets/body_viewer_panel.dart';

/// Body Insights: a member's lab results shown on a 3D body, with the same information
/// in lists below for anyone who can't or doesn't want to use the 3D view.
class BodyInsightsScreen extends ConsumerStatefulWidget {
  final String memberId;

  /// Opens with this area selected (from "Show on body").
  final String? initialArea;

  const BodyInsightsScreen(
      {super.key, required this.memberId, this.initialArea});

  @override
  ConsumerState<BodyInsightsScreen> createState() => _BodyInsightsScreenState();
}

class _BodyInsightsScreenState extends ConsumerState<BodyInsightsScreen>
    with WidgetsBindingObserver {
  late String _memberId = widget.memberId;
  DateTime? _asOf;
  String? _area;
  String? _structure;
  BodyLayers _layers = BodyLayers.organs;
  bool _xray = true;
  BodyViewerStatus _status = BodyViewerStatus.loading;
  late final BodyViewController _viewer;
  StreamSubscription<BodyEvent>? _events;
  String? _loadedSex;
  Map<String, AreaState>? _sentHighlights;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final area = widget.initialArea;
    if (area != null && AnatomyAreas.byId(area) != null) _area = area;
    _viewer = ref.read(bodyViewControllerFactoryProvider)();
    _events = _viewer.events.listen(_onEvent);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _events?.cancel();
    _viewer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _viewer.resume();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _viewer.pause();
    }
  }

  void _onEvent(BodyEvent e) {
    if (!mounted) return;
    switch (e) {
      case BodyReady():
        setState(() => _status = BodyViewerStatus.ready);
        _viewer.setLayers(_layers);
        _viewer.setXray(_xray);
        if (_area != null) _viewer.focus(area: _area);
      case BodySelected(:final area, :final key):
        setState(() {
          _area = area;
          _structure = area == null ? key : null;
        });
        _viewer.focus(area: area, key: area == null ? key : null);
      case BodyCleared():
        _clearSelection();
      case BodyUnsupported() || BodyError():
        setState(() => _status = BodyViewerStatus.unsupported);
      case BodyContextLost():
        setState(() => _status = BodyViewerStatus.loading);
      case BodyContextRestored():
        setState(() => _status = BodyViewerStatus.ready);
    }
  }

  void _selectArea(String id) {
    _structure = null;
    setState(() => _area = id);
    if (_status == BodyViewerStatus.ready) _viewer.focus(area: id);
  }

  void _clearSelection() {
    if (_area == null && _structure == null) return;
    setState(() => _area = _structure = null);
    _viewer.clearFocus();
  }

  void _switchMember(Member m) {
    if (m.id == _memberId) return;
    _clearSelection();
    setState(() {
      _memberId = m.id;
      _asOf = null;
    });
  }

  void _toggleXray() {
    setState(() => _xray = !_xray);
    _viewer.setXray(_xray);
  }

  void _reset() {
    setState(() => _area = _structure = null);
    _viewer.reset();
  }

  void _setLayers(BodyLayers layers) {
    setState(() => _layers = layers);
    _viewer.setLayers(layers);
  }

  /// Loads the body for [sex] when it changes (first open, or another member).
  void _syncModel(AnatomyManifest manifest, String sex) {
    if (_loadedSex == sex || _status == BodyViewerStatus.unsupported) return;
    _loadedSex = sex;
    _sentHighlights = null;
    _status = BodyViewerStatus.loading;
    _viewer.load(manifest.model(sex));
  }

  void _syncHighlights(BodyMap map) {
    final next = map.highlights;
    if (_sentHighlights != null && mapEquals(_sentHighlights, next)) return;
    _sentHighlights = next;
    _viewer.setHighlights(next);
  }

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(_memberId));
    final sex = bodySexFor(member, ref.watch(bodySexChoiceProvider(_memberId)));
    final manifest = ref.watch(anatomyManifestProvider).valueOrNull;
    final key = (memberId: _memberId, asOf: _asOf, sex: sex);
    final mapAsync = ref.watch(bodyMapProvider(key));
    final map = mapAsync.valueOrNull;
    if (manifest != null) _syncModel(manifest, sex);
    if (map != null) _syncHighlights(map);

    return PopScope(
      canPop: _area == null && _structure == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clearSelection();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            StandardAppHeader(
              title: 'Body Insights',
              subtitle: map?.latestDate == null
                  ? null
                  : 'Latest result ${BodyFormat.date(map!.latestDate!)}',
              onBack: () => context.pop(),
              actions: [
                IconButton(
                  tooltip: 'About Body Insights',
                  icon: const Icon(Icons.info_outline_rounded),
                  onPressed: () => showBodyAboutSheet(context),
                ),
              ],
            ),
            ActiveMemberBar(
                activeMemberId: _memberId, onSelected: _switchMember),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                final big = MediaQuery.textScalerOf(context).scale(10) > 13;
                final height =
                    (c.maxHeight * (big ? 0.42 : 0.5)).clamp(200.0, 460.0);
                return Column(
                  children: [
                    SizedBox(height: height, child: _viewerPanel(manifest)),
                    Expanded(
                      child: BodyInfoPane(
                        memberId: _memberId,
                        member: member,
                        sex: sex,
                        map: mapAsync,
                        asOf: _asOf,
                        area: _area,
                        structure: _structure == null
                            ? null
                            : manifest?.model(sex).byKey(_structure!),
                        onAsOf: (d) => setState(() => _asOf = d),
                        onArea: _selectArea,
                        onClose: _clearSelection,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewerPanel(AnatomyManifest? manifest) => BodyViewerPanel(
        viewer: _viewer,
        status: _status,
        xray: _xray,
        onToggleXray: _toggleXray,
        onLayers: manifest == null
            ? null
            : () => showBodyLayersSheet(
                  context,
                  layers: _layers,
                  organCategories:
                      manifest.model(_loadedSex ?? 'female').organCategories,
                  onChanged: _setLayers,
                ),
        onView: _viewer.setView,
        onZoom: _viewer.zoom,
        onReset: _reset,
      );
}
