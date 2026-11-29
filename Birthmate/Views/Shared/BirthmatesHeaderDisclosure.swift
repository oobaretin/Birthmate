import SwiftUI

/// Progressive disclosure for Birthmates list chrome (filter stays visible; details tuck away).
struct BirthmatesHeaderDisclosure<PickerContent: View, DetailsContent: View, LabelContent: View>: View {
    @Binding var isExpanded: Bool
    @ViewBuilder var picker: () -> PickerContent
    @ViewBuilder var details: () -> DetailsContent
    @ViewBuilder var label: () -> LabelContent

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            picker()

            DisclosureGroup(isExpanded: $isExpanded) {
                details()
                    .padding(.top, 4)
            } label: {
                label()
            }
            .tint(BirthmateTheme.accent)
        }
        .birthmateAnimation(BirthmateMotion.quickSpring, value: isExpanded)
    }
}