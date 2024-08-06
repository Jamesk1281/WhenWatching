//
//  OrdinalSuffix.swift
//  WhenWatching
//
//  Created by James . on 7/10/24.
//

import Foundation
import SwiftUI

func ordinalSuffix(of number: Int) -> String {
    let suffix: String
    let ones = number % 10
    let tens = (number / 10) % 10

    if tens == 1 {
        suffix = "th"
    } else {
        switch ones {
        case 1: suffix = "st"
        case 2: suffix = "nd"
        case 3: suffix = "rd"
        default: suffix = "th"
        }
    }
    
    return "\(number)\(suffix)"
}

func customRound(_ number: Float, places: Int) -> Float {
    let multiplier = pow(10.0, Float(places))
    return (number * multiplier).rounded() / multiplier
}

func cleanText(_ text: String) -> String {
    return text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
}

var overlayShadow: some View {
    Rectangle()
        .aspectRatio(1/2, contentMode: .fill)
        .ignoresSafeArea()
        .foregroundStyle(Color.gray)
        .opacity(0.5)
}
var overlayBackground: some View {
    Rectangle()
        .aspectRatio(contentMode: .fit)
        .foregroundStyle(Color.black)
        .shadow(radius: 5)
        .cornerRadius(10)
        .padding()
}


func makeBatterLine(atBats: [AtBat]) -> String {
    var lineHits = 0
    var lineAtBats = atBats.count
    var lineRBIs = 0
    var events: [String] = []

    for atBat in atBats {
        if atBat.bases > 0 {
            lineHits += 1
            switch atBat.bases {
            case 2: events.append("2B")
            case 3: events.append("3B")
            case 4: events.append("HR")
            default: break
            }
        }
        if atBat.walk {
            lineAtBats -= 1
            events.append("BB")
        } else if atBat.hitByPitch {
            lineAtBats -= 1
            events.append("HBP")
        } else if atBat.strikeout {
            events.append("SO")
        } else if atBat.sacrificeFly {
            lineAtBats -= 1
        }
        lineRBIs += atBat.RBIs
    }
    
    var batterLine = "\(lineHits)/\(lineAtBats)"
    if !events.isEmpty {
        batterLine += ", " + events.joined(separator: ", ")
    }
    if lineRBIs > 0 {
        batterLine += ", \(lineRBIs) RBI"
    }
    
    return batterLine
}
