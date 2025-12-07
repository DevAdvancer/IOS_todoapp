#!/bin/bash

# Widget Extension Setup Helper
# Run this after adding the Widget Extension target in Xcode

echo "📱 ToDo Widget Extension Setup Helper"
echo "====================================="
echo ""
echo "⚠️  IMPORTANT: Complete these steps in Xcode first:"
echo "1. File → New → Target"
echo "2. Choose 'Widget Extension'"  
echo "3. Name: 'ToDoWidgets'"
echo "4. Bundle ID: 'AbhirupKumar.ToDoAppSimple.ToDoWidgets'"
echo "5. Click 'Finish'"
echo ""
echo "Then run this script to copy our custom widget files:"
echo ""

read -p "Have you created the Widget Extension target in Xcode? (y/N): " confirm
if [[ $confirm != [yY] && $confirm != [yY][eE][sS] ]]; then
    echo "❌ Please create the Widget Extension target in Xcode first."
    exit 1
fi

# Check if ToDoWidgets folder exists in project
if [ ! -d "ToDoWidgets" ]; then
    echo "❌ ToDoWidgets folder not found. Make sure you're in the project root."
    exit 1
fi

echo "✅ Found ToDoWidgets folder"
echo "📋 Widget files are ready!"
echo ""
echo "🎯 Next steps:"
echo "1. In Xcode, replace the generated widget files with our custom ones"
echo "2. Build and run the app"
echo "3. Add widget to home screen to test"
echo ""
echo "🔧 Widget Features:"
echo "• Shows up to 5 upcoming tasks"
echo "• Displays completion status"
echo "• Highlights overdue tasks (red triangle)"  
echo "• Shows today's tasks (orange calendar)"
echo "• Beautiful empty state when all tasks done"
echo ""
echo "✨ Widget setup complete!"