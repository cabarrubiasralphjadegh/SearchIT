#!/bin/bash
# Desktop app: adds the About screen (new "info" icon in the sidebar).
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f MoreScreens.java ] && [ -f AppShell.java ] && [ -f SearchITWindow.java ] || { echo "Run make_desktop2.sh first, in the main folder"; exit 1; }

python3 - <<'PY'
# 1. the About screen, added to MoreScreens.java
s = open('MoreScreens.java').read()
if 'static JPanel about(' not in s:
    code = '''
    // ------------------------------------------------------------------
    // About
    // ------------------------------------------------------------------

    /** What Search IT is, what it can do, what it is built with, and who made it. */
    static JPanel about(ArticleManager manager, String[] categories) {
        JPanel body = column();
        JPanel p = ToolScreens.screen("About", "What Search IT is and what it can do.", body, null);
        int total = manager.getAllArticles().size();
        body.add(aboutCard("SEARCH IT 1.0",
                "A Java-based IT learning and resource discovery platform with " + total
                        + " articles across " + categories.length + " categories."));
        body.add(Box.createVerticalStrut(12));
        body.add(aboutCard("WHAT YOU CAN DO",
                "+  Search topics, terms and sections, and filter by category<br>"
                        + "+  Read full articles, with numbered sections<br>"
                        + "+  Save favorites and see your reading history<br>"
                        + "+  Follow a study plan and track your progress<br>"
                        + "+  Take quizzes (140 questions)<br>"
                        + "+  Switch between Dark and Light themes"));
        body.add(Box.createVerticalStrut(12));
        body.add(aboutCard("BUILT WITH",
                "Java and Swing. Accounts (passwords are stored hashed) and progress are saved on this computer only."));
        body.add(Box.createVerticalStrut(12));
        body.add(aboutCard("PROJECT",
                "Final project for Programming 1 (Java), BSIT.<br>Developer: Ralph Jade L. Cabarrubias"));
        return p;
    }

    private static JComponent aboutCard(String kicker, String html) {
        ToolScreens.Card c = new ToolScreens.Card(new BorderLayout(0, 8));
        c.add(label(kicker, Fx.body(Font.BOLD, 13f), Theme.kicker()), BorderLayout.NORTH);
        c.add(label("<html><body style='width:520px'>" + html + "</body></html>",
                Fx.body(Font.PLAIN, 15f), Theme.text()), BorderLayout.CENTER);
        c.setMaximumSize(new Dimension(Integer.MAX_VALUE, c.getPreferredSize().height));
        return c;
    }
'''
    i = s.rstrip().rfind('}')
    s = s[:i] + code + '}\n'
    open('MoreScreens.java', 'w').write(s)
    print('About screen added')

# 2. the "info" icon in AppShell.java
s = open('AppShell.java').read()
if 'case "info":' not in s:
    old = '            case "logout":'
    new = '''            case "info":
                g.draw(new Ellipse2D.Double(-8, -8, 16, 16));
                g.draw(new java.awt.geom.Line2D.Double(0, -1, 0, 4));
                g.fill(new Ellipse2D.Double(-1, -5.5, 2, 2));
                break;
            case "logout":'''
    assert old in s, 'logout icon not found'
    s = s.replace(old, new, 1)
    open('AppShell.java', 'w').write(s)
    print('info icon added')

# 3. the About entry in the sidebar, just before Settings
s = open('SearchITWindow.java').read()
if '"about"' not in s:
    old = '        shell.addScreen("settings", "Settings", "gear",'
    new = '''        shell.addScreen("about", "About", "info",
                MoreScreens.about(manager, CATEGORIES), false, null);
''' + old
    assert old in s, 'settings entry not found'
    s = s.replace(old, new, 1)
    open('SearchITWindow.java', 'w').write(s)
    print('About added to the sidebar')
PY

echo "About screen added. Now compile and run as before."
