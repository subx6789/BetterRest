//
//  ContentView.swift
//  BetterRest
//
//  Created by Subhajit Sarkar on 20/10/25.
//

import CoreML
import SwiftUI

struct ContentView: View {
    
    @State private var wakeUp = defaultWakeTime
    @State private var sleepAmount = 8.0
    @State private var coffeeAmount = 1
    
    @State private var recommendedBedtime = ""
    
    static var defaultWakeTime: Date {
        var components = DateComponents()
        components.hour = 5
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }
    
    func calculateBedtime(){
        do{
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)
            
            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUp)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60
            
            let prediction = try model.prediction(wake: Double(hour + minute), estimatedSleep: sleepAmount, coffee: Double(coffeeAmount))
            
            let sleepTime = wakeUp - prediction.actualSleep
            
            recommendedBedtime = sleepTime.formatted(date: .omitted, time: .shortened)
        } catch {
            recommendedBedtime = "Error calculating Bedtime"
        }
    }
    
    var body: some View {
        NavigationStack{
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("When do you want to wake up?")
                            .font(.headline)
                        HStack {
                            Spacer()
                            DatePicker("Please enter a time", selection: $wakeUp, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                        }
                    }
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Desired amount of sleep")
                            .font(.headline)
                        
                        Stepper("\(sleepAmount.formatted()) hours", value: $sleepAmount, in: 4...12, step: 0.25)
                    }
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 5) {
                        Picker("Daily coffee intake", selection: $coffeeAmount){
                            ForEach(1...20, id: \.self){
                                Text("^[\($0) cup](inflect: true)")
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
                
                Section ("Recommended Bedtime") {
                    Text(recommendedBedtime.isEmpty ? "Tap Calculate 👇" : recommendedBedtime)
                        .font(.title3)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity, alignment: .center)

                }
                
                Section {
                    Button("Calculate Bedtime") {
                        calculateBedtime()
                    }
                    .frame(maxWidth: .infinity)
                    .font(.headline)
                }
            }
            .navigationTitle("BetterRest")
        }
    }
}

#Preview {
    ContentView()
}
