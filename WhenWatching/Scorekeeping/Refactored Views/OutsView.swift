//
//  OutsView.swift
//  WhenWatching
//
//  Created by James . on 7/10/24.
//

import SwiftUI

struct OutsView: View {
    var outs: Int
    
    var body: some View {
        HStack {
            switch outs {
            case 0: drawOut(false); drawOut(false); drawOut(false)
            case 1: drawOut(true); drawOut(false); drawOut(false)
            case 2: drawOut(true); drawOut(true); drawOut(false)
            case 3: drawOut(true); drawOut(true); drawOut(true)
            default: drawOut(false); drawOut(false); drawOut(false)
            }
        }.padding()
    }
    
    func drawOut(_ outMade: Bool) -> some View {
        Circle()
            .foregroundStyle(outMade ? Color.red : Color.black)
            .overlay(
                Circle()
                    .stroke(Color.black, lineWidth: 3.5)
            )
    }
}

#Preview {
    OutsView(outs: 1)
}
