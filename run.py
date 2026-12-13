#!/usr/bin/env python3
"""
Pinguim AI - Entry Point
Assistente de voz offline, gratuito e que roda no seu computador.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).parent
sys.path.insert(0, str(ROOT / "src"))


def main():
    """Entry point principal"""
    if len(sys.argv) > 1 and sys.argv[1] == 'cli':
        # Modo terminal (sem GUI)
        from voice_assistant import VoiceAssistant
        assistant = VoiceAssistant()
        assistant.run()
    else:
        # Modo GUI (padrão)
        from gui import PinguimGUI
        app = PinguimGUI()
        app.run()


if __name__ == "__main__":
    main()