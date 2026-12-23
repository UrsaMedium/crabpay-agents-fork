import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

Future<PickerDateRange?> showWebMaterialOrdersDateRangePickerDialog({
  required BuildContext context,
  required OrdersViewLayout layout,
}) {
  return showDialog<PickerDateRange>(
    context: context,
    builder: (context) => WebMaterialDateRangeDialog(layout: layout),
  );
}

class WebMaterialDateRangeDialog extends StatefulWidget {
  final OrdersViewLayout layout;

  const WebMaterialDateRangeDialog({super.key, required this.layout});

  @override
  State<WebMaterialDateRangeDialog> createState() => _WebMaterialDateRangeDialogState();
}

class _WebMaterialDateRangeDialogState extends State<WebMaterialDateRangeDialog> {
  PickerDateRange? _selectedRange;

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final colorScheme = context.appColorScheme;
    final maxDialogHeight = MediaQuery.sizeOf(context).height * .9;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(layout.dialogCornerRadius)),
      clipBehavior: Clip.antiAlias,
      insetPadding: layout.dialogInsetPadding,
      backgroundColor: colorScheme.surfaceContainer,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: layout.datePickerDialogWidth,
          maxHeight: maxDialogHeight,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  layout.cardHeaderPadding.left,
                  layout.cardHeaderPadding.top,
                  layout.cardHeaderPadding.right / 2,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.tapHereToPickDates,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: layout.bodyFontSize,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: context.l10n.close,
                      constraints: BoxConstraints(
                        minWidth: layout.minTapTargetSize,
                        minHeight: layout.minTapTargetSize,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: layout.datePickerHeight,
                child: SfDateRangePicker(
                  backgroundColor: Colors.transparent,
                  selectionMode: DateRangePickerSelectionMode.range,
                  showNavigationArrow: true,
                  rangeSelectionColor: colorScheme.surfaceContainerHighest,
                  startRangeSelectionColor: colorScheme.primary,
                  endRangeSelectionColor: colorScheme.primary,
                  todayHighlightColor: colorScheme.tertiary,
                  headerStyle: DateRangePickerHeaderStyle(
                    backgroundColor: Colors.transparent,
                    textAlign: TextAlign.center,
                    textStyle: TextStyle(
                      fontSize: layout.datePickerHeaderFontSize,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  monthViewSettings: DateRangePickerMonthViewSettings(
                    firstDayOfWeek: 1,
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      textStyle: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onSelectionChanged: (args) {
                    if (args.value is PickerDateRange) {
                      setState(() {
                        _selectedRange = args.value as PickerDateRange;
                      });
                    } else {
                      setState(() {
                        _selectedRange = null;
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
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(context.l10n.cancel),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(64, layout.minTapTargetSize),
                          textStyle: TextStyle(fontSize: layout.bodyFontSize),
                        ),
                        onPressed: _selectedRange?.startDate == null || _selectedRange?.endDate == null
                            ? null
                            : () => Navigator.of(context).pop(_selectedRange),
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
