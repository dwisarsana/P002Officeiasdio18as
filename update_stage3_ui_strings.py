import re

with open("lib/features/production/widgets/stage3_customization.dart", "r") as f:
    content = f.read()

# Replace UI string literals if they exist (they might not be named exactly as searched)
content = content.replace("'Walls & Tiles'", "'Desks'")
content = content.replace('"Walls & Tiles"', '"Desks"')
content = content.replace("'Wall Tile'", "'Desk Style'")
content = content.replace('"Wall Tile"', '"Desk Style"')

content = content.replace("'Vanity'", "'Seating'")
content = content.replace('"Vanity"', '"Seating"')
content = content.replace("'Vanity Style'", "'Seating Style'")
content = content.replace('"Vanity Style"', '"Seating Style"')

content = content.replace("'Lighting'", "'Office Lighting'")
content = content.replace('"Lighting"', '"Office Lighting"')

with open("lib/features/production/widgets/stage3_customization.dart", "w") as f:
    f.write(content)
