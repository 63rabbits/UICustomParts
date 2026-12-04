//
//  YearMonthPicker.swift
//  UICustomParts
//
//  Created by rabbit on 2026/10/22.
//

import SwiftUI

struct YearMonthPicker: View {
    @Binding var selectedDate: Date
    let startYear: Int
    let startMonth: Int
    let stopYear: Int
    let stopMonth: Int
    
    static let defaultStartYear: Int = 1900
    static let defaultStartMonth: Int = 1
    static let defaultStopYear: Int = 2100
    static let defaultStopMonth: Int = 12

    @State private var isShowingModal = false
    @State private var currentYear: Int
    @State private var currentMonth: Int
    
    init(selectedDate: Binding<Date>,
         startYear: Int = defaultStartYear, startMonth: Int = defaultStartMonth,
         stopYear: Int = defaultStopYear, stopMonth: Int = defaultStopMonth) {
        self._selectedDate = selectedDate
        let components = Calendar.current.dateComponents([.year, .month], from: selectedDate.wrappedValue)
        self._currentYear = State(initialValue: components.year ?? YearMonthPicker.defaultStartYear)
        self._currentMonth = State(initialValue: components.month ?? YearMonthPicker.defaultStartMonth)
        self.startYear = startYear
        self.startMonth = startMonth
        self.stopYear = stopYear
        self.stopMonth = stopMonth
    }
    
    var body: some View {
        
        HStack {
            Button("Now") {
                let now = YearMonthPicker.getNowYearMonth()
                currentYear = now.year
                currentMonth = now.month
            }
            .frame(width: 50, alignment: .center)
            
            Text("\(selectedDate, formatter: dateFormatter)")
                .frame(width: 80, alignment: .center)
                .font(.system(size: 14))
                .monospaced()
                .onTapGesture { isShowingModal = true }
            
            Button("<") { addMonth(-1) }
            .frame(width: 30, alignment: .center)

            Button(">") { addMonth(1) }
            .frame(width: 30, alignment: .center)
        }
        .focusEffectDisabled()
        .popover(
            isPresented: $isShowingModal,
            attachmentAnchor: .rect(.bounds),
            arrowEdge: .bottom) {
            YearMonthSelector(
                year: currentYear,
                month: currentMonth,
                startYear: startYear,
                startMonth: startMonth,
                stopYear: stopYear,
                stopMonth: stopMonth,
                onSelect: { newYear, newMonth in
                    currentYear = newYear
                    currentMonth = newMonth
                    isShowingModal = false
                }
            )
        }
        .onAppear {
            updateSelectedDate()
        }
        .onChange(of: [currentYear, currentMonth]) { oldValue, newValue in
            updateSelectedDate()
        }
    }
    
    static func getNowYearMonth() -> (year: Int, month: Int) {
        let components = Calendar.current.dateComponents([.year, .month], from: .now)
        let year = components.year ?? YearMonthPicker.defaultStartYear
        let month = components.month ?? YearMonthPicker.defaultStartMonth
        return (year, month)
    }
    
    private func addMonth(_ increment: Int) {
        currentMonth += increment
        if (currentMonth < 1) {
            currentMonth = 12
            currentYear -= 1
        }
        else if (currentMonth > 12) {
            currentMonth = 1
            currentYear += 1
        }
        
        let current = currentYear * 100 + currentMonth
        let start = startYear * 100 + startMonth
        let stop = stopYear * 100 + stopMonth

        if current < start {
            currentYear = startYear
            currentMonth = startMonth
        }
        else if current > stop {
            currentYear = stopYear
            currentMonth = stopMonth
        }
        
    }

    private func updateSelectedDate() {
        var components = DateComponents()
        components.year = currentYear
        components.month = currentMonth
        components.day = 1              // The date is fixed to the 1st.
        if let newDate = Calendar.current.date(from: components) {
            selectedDate = newDate
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy / MM"
        return formatter
    }

}


struct YearMonthSelector: View {
    let prevYear: Int
    let prevMonth: Int
    let startYear: Int
    let startMonth: Int
    let stopYear: Int
    let stopMonth: Int
    var onSelect: (Int, Int) -> Void
   
    
    @State private var currentYear: Int
    @State private var currentMonth: Int
    @State private var hoveredItem: Int? = nil
    
    init(year: Int, month: Int,
         startYear: Int = 1900, startMonth: Int = 1, stopYear: Int = 2100, stopMonth: Int = 12,
         onSelect: @escaping (Int, Int) -> Void) {
        self.prevYear = year
        self.prevMonth = month
        
        self._currentYear = State(initialValue: year)
        self._currentMonth = State(initialValue: month)
        self.startYear = startYear
        self.startMonth = startMonth
        self.stopYear = stopYear
        self.stopMonth = stopMonth
        self.onSelect = onSelect
    }
    
    var body: some View {
        VStack() {
            HStack {
                Button("<") { addYear(-1) }
                                
                Text(String(format: "%d", currentYear))
                    .frame(width: 40, alignment: .center)
                    .font(.system(size: 14))
                    .monospaced()

                Button(">") { addYear(1) }
            }
            .focusEffectDisabled()
            
            Divider()
            
            days

        }
        .fixedSize()
        .padding(10)
    }

    private var days: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(25), spacing: 0), count: 6),
                  spacing: 0) {
            
            ForEach(1...12, id: \.self) { index in
                let isSelected = (prevYear == currentYear &&  prevMonth == index)
                
                Text("\(index)")
                    .frame(maxWidth: .infinity)
                    .background(
                        isSelected ? .red :
                            hoveredItem == index ? .blue :
                            Color(.windowBackgroundColor))
                    .foregroundColor(
                        isSelected ? .white :
                            !allowHit(year: currentYear, month: index) ? .primary.opacity(0) :
                                hoveredItem == index ? .white :
                                    .primary)
                    .onHover { hovering in
                        hoveredItem = hovering ? index : nil
                    }
                    .allowsHitTesting(allowHit(year: currentYear, month: index))
                    .onTapGesture {
                        onSelect(currentYear, index)
                    }
                    .cornerRadius(10)
            }
        }
    }
    
    private func addYear(_ increment: Int) {
        currentYear += increment
        if currentYear < startYear {
            currentYear = startYear
        }
        else if currentYear > stopYear {
            currentYear = stopYear
        }
    }
    
    private func allowHit(year: Int, month: Int) -> Bool {
        let current = year * 100 + month
        let start = startYear * 100 + startMonth
        let stop = stopYear * 100 + stopMonth
        
        if current >= start && current <= stop {
            return true
        }

        return false
    }
    
}
