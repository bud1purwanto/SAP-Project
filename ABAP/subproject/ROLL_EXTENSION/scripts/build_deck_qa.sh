export SK=$(ls -d /home/abap/.claude/skills/synced/*/pptx) NODE_PATH=$PWD/node_modules
node deck_qa.js && v/bin/python embed.py deck_qa.pptx && v/bin/python $SK/scripts/office/validate.py deck_qa.pptx && PATH=$PWD/v/bin:$PATH v/bin/python $SK/scripts/office/soffice.py --headless --convert-to pdf deck_qa.pptx >/dev/null && rm -f slide-*.jpg && pdftoppm -jpeg -r 80 deck_qa.pdf slide && ls slide-*
