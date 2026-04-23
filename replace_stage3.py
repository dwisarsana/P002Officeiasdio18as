import re

with open("lib/features/production/widgets/stage3_customization.dart", "r") as f:
    content = f.read()

# Replacements
content = content.replace("final List<TileOption> _walls =", "final List<TileOption> _desks =")
content = content.replace("String _selectedWall = 'Zellige Tiles';", "String _selectedDesk = 'Wooden Desk';")
content = content.replace("const TileOption('Zellige Tiles', Color(0xFFF1F0EB), Icons.grid_4x4_rounded),", "const TileOption('Wooden Desk', Color(0xFFD4A574), Icons.table_restaurant_rounded),")
content = content.replace("const TileOption('Subway Tiles', Color(0xFFFFFFFF), Icons.view_comfy_rounded),", "const TileOption('Glass Desk', Color(0xFFE5E7EB), Icons.check_box_outline_blank_rounded),")
content = content.replace("const TileOption('White Marble', Color(0xFFE5E7EB), Icons.layers_rounded),", "const TileOption('Standing Desk', Color(0xFF94A3B8), Icons.unfold_more_rounded),")
content = content.replace("const TileOption('Raw Concrete', Color(0xFF94A3B8), Icons.texture_rounded),", "const TileOption('Executive Desk', Color(0xFF523B2A), Icons.weekend_rounded),")
content = content.replace("const TileOption('Green Slate', Color(0xFF166534), Icons.window_rounded),", "const TileOption('Minimalist Desk', Color(0xFFF8FAFC), Icons.minimize_rounded),")
content = content.replace("const TileOption('Terrazzo', Color(0xFFD4D4D8), Icons.grain_rounded),", "const TileOption('L-Shaped Desk', Color(0xFF0F172A), Icons.square_foot_rounded),")

content = content.replace("final List<TileOption> _vanities =", "final List<TileOption> _seating =")
content = content.replace("String _selectedVanity = 'Floating Oak';", "String _selectedSeating = 'Ergonomic Chair';")
content = content.replace("const TileOption('Floating Oak', Color(0xFFD4A574), Icons.reorder_rounded),", "const TileOption('Ergonomic Chair', Color(0xFF0F172A), Icons.chair_alt_rounded),")
content = content.replace("const TileOption('Vintage Walnut', Color(0xFF523B2A), Icons.weekend_rounded),", "const TileOption('Executive Chair', Color(0xFF523B2A), Icons.chair_rounded),")
content = content.replace("const TileOption('Minimalist White', Color(0xFFF8FAFC), Icons.minimize_rounded),", "const TileOption('Mesh Task Chair', Color(0xFF94A3B8), Icons.event_seat_rounded),")
content = content.replace("const TileOption('Stone Pedestal', Color(0xFF64748B), Icons.album_rounded),", "const TileOption('Lounge Sofa', Color(0xFFD4A574), Icons.weekend_rounded),")
content = content.replace("const TileOption('Matte Black', Color(0xFF0F172A), Icons.square_rounded),", "const TileOption('Drafting Stool', Color(0xFF166534), Icons.trip_origin_rounded),")


content = content.replace("String _selectedLighting = 'Morning Spa';", "String _selectedLighting = 'Natural Light';")
content = content.replace("const LightingOption('Morning Spa', Color(0xFFBAE6FD), Icons.wb_sunny_rounded),", "const LightingOption('Natural Light', Color(0xFFBAE6FD), Icons.wb_sunny_rounded),")
content = content.replace("const LightingOption('Candlelight', Color(0xFFFDE68A), Icons.local_fire_department_rounded),", "const LightingOption('Warm LED', Color(0xFFFDE68A), Icons.lightbulb_rounded),")
content = content.replace("const LightingOption('Bright Daylight', Color(0xFFF1F5F9), Icons.light_mode_rounded),", "const LightingOption('Bright Daylight', Color(0xFFF1F5F9), Icons.light_mode_rounded),")
content = content.replace("const LightingOption('Evening Glow', Color(0xFFFDBA74), Icons.wb_twilight_rounded),", "const LightingOption('Studio Light', Color(0xFFFDBA74), Icons.highlight_rounded),")
content = content.replace("const LightingOption('Neon Accent', Color(0xFFC4B5FD), Icons.auto_awesome_rounded),", "const LightingOption('Neon Accent', Color(0xFFC4B5FD), Icons.auto_awesome_rounded),")

content = content.replace("final Set<String> _selectedAccessories = {'Rain Shower'};", "final Set<String> _selectedAccessories = {'Whiteboard'};")
content = content.replace("_AccessoryOption('Dual Vanity', Icons.face_rounded, const Color(0xFF9B6FAB)),", "_AccessoryOption('Whiteboard', Icons.edit_note_rounded, const Color(0xFF9B6FAB)),")
content = content.replace("_AccessoryOption('Heated Floor', Icons.whatshot_rounded, const Color(0xFFF97316)),", "_AccessoryOption('Bookshelf', Icons.book_rounded, const Color(0xFFF97316)),")
content = content.replace("_AccessoryOption('Steam Shower', Icons.cloud_rounded, const Color(0xFF06B6D4)),", "_AccessoryOption('Filing Cabinet', Icons.inventory_2_rounded, const Color(0xFF06B6D4)),")
content = content.replace("_AccessoryOption('Towel Warmer', Icons.dry_cleaning_rounded, const Color(0xFF8B5CF6)),", "_AccessoryOption('Corkboard', Icons.push_pin_rounded, const Color(0xFF8B5CF6)),")
content = content.replace("_AccessoryOption('LED Strips', Icons.light_rounded, const Color(0xFFFBBF24)),", "_AccessoryOption('LED Strips', Icons.light_rounded, const Color(0xFFFBBF24)),")
content = content.replace("_AccessoryOption('Indoor Plants', Icons.eco_rounded, const Color(0xFF166534)),", "_AccessoryOption('Indoor Plants', Icons.eco_rounded, const Color(0xFF166534)),")
content = content.replace("_AccessoryOption('Aromatherapy', Icons.spa_rounded, const Color(0xFF10B981)),", "_AccessoryOption('Coffee Machine', Icons.coffee_rounded, const Color(0xFF10B981)),")
content = content.replace("_AccessoryOption('Rain Shower', Icons.water_rounded, const Color(0xFF0369A1)),", "_AccessoryOption('Dual Monitors', Icons.monitor_rounded, const Color(0xFF0369A1)),")

# Variables in the prompt
content = content.replace("Walls: elegant $_selectedWall.", "Workspace: elegant $_selectedDesk.")
content = content.replace("Vanity: $_selectedVanity with a $_selectedShape mirror.", "Seating: comfortable $_selectedSeating setup.")
content = content.replace("All hardware and faucets:", "Accessories and fixtures:")
content = content.replace("_walls", "_desks")
content = content.replace("_vanities", "_seating")
content = content.replace("_selectedWall", "_selectedDesk")
content = content.replace("_selectedVanity", "_selectedSeating")

# UI text
content = content.replace("\"Walls/Tiles\"", "\"Desks\"")
content = content.replace("\"Vanity\"", "\"Seating\"")
content = content.replace("\"Lighting\"", "\"Office Lighting\"")

with open("lib/features/production/widgets/stage3_customization.dart", "w") as f:
    f.write(content)
