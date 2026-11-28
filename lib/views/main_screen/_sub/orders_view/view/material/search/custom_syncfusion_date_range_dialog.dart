import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

Future<PickerDateRange?> openDateRangePicker(
  BuildContext context, {
  required OrdersViewLayout layout,
}) async {
  final PickerDateRange? result = await showDialog<PickerDateRange>(
    context: context,
    builder: (context) {
      return CustomSyncfusionDateRangeDialog(layout: layout);
    },
  );
  return result;
}

class CustomSyncfusionDateRangeDialog extends StatefulWidget {
  final OrdersViewLayout layout;
  const CustomSyncfusionDateRangeDialog({super.key, required this.layout});

  @override
  State<CustomSyncfusionDateRangeDialog> createState() => _CustomSyncfusionDateRangeDialogState();
}

class _CustomSyncfusionDateRangeDialogState extends State<CustomSyncfusionDateRangeDialog> {
  PickerDateRange? _selectedRange;
  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: .circular(layout.dialogCornerRadius)),
      clipBehavior: .antiAlias,
      insetPadding: layout.dialogInsetPadding,
      backgroundColor: context.appColorScheme.surfaceContainer,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.datePickerDialogWidth),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: layout.datePickerHeight,
                child: SfDateRangePicker(
                  backgroundColor: Colors.transparent,
                  selectionMode: .range,
                  showNavigationArrow: true,
                  rangeSelectionColor: context.appColorScheme.surfaceContainerHighest,
                  startRangeSelectionColor: context.appColorScheme.primary,
                  endRangeSelectionColor: context.appColorScheme.primary,
                  todayHighlightColor: context.appColorScheme.tertiary,
                  headerStyle: DateRangePickerHeaderStyle(
                    backgroundColor: Colors.transparent,
                    textAlign: .center,
                    textStyle: TextStyle(
                      fontSize: layout.datePickerHeaderFontSize,
                      fontWeight: .w600,
                      color: context.appColorScheme.onSurface,
                    ),
                  ),
                  monthViewSettings: DateRangePickerMonthViewSettings(
                    firstDayOfWeek: 1,
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      textStyle: TextStyle(
                        color: context.appColorScheme.primary,
                        fontWeight: .bold,
                      ),
                    ),
                  ),
                  onSelectionChanged: (args) {
                    if (args.value is PickerDateRange) {
                      setState(() {
                        _selectedRange = args.value;
                      });
                    }
                  },
                ),
              ),
              Padding(
                padding: layout.cardHeaderPadding,
                child: Row(
                  spacing: layout.cardSectionSpacing,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(64, layout.minTapTargetSize),
                          textStyle: TextStyle(fontSize: layout.bodyFontSize),
                        ),
                        onPressed: () {
                          context.pop();
                        },
                        child: Text(context.l10n.cancel),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(64, layout.minTapTargetSize),
                          textStyle: TextStyle(fontSize: layout.bodyFontSize),
                        ),
                        onPressed: () {
                          context.pop(_selectedRange);
                        },
                        child: Text(context.l10n.search),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
