//
//  WidgetBundle.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//
//  IMPORTANT: This file MUST be in a Widget Extension target (not the main app target)
//  to appear in the widget gallery. Follow these steps:
//
//  1. In Xcode: File → New → Target → Widget Extension
//  2. Name it "QuoteWidgetExtension"
//  3. Move QuoteOfTheDayWidget.swift and WidgetBundle.swift to the new target
//  4. Uncomment @main below (remove the // before @main)
//  5. Make sure the Widget Extension target has the same bundle identifier prefix

import WidgetKit
import SwiftUI

// Remove @main for now - it conflicts with Brewapps_AssignmentApp.swift
// Uncomment @main when this file is moved to the Widget Extension target
// @main
struct QuoteWidgetBundle: WidgetBundle {
    var body: some Widget {
        QuoteOfTheDayWidget()
    }
}
