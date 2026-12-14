import importlib.util
import json
import sys
import webbrowser
from contextlib import chdir
from pathlib import Path
from tkinter import messagebox
import ctk_markdown as ctkm
import customtkinter as ctk
import requests
from PIL import Image
from customtkinter import filedialog


def get_path(name):
    if getattr(sys, "frozen", False):
        path = Path(sys.executable).resolve().parent / name
    else:
        path = Path(__file__).resolve().parent / name
    return path


def get_code():
    path = get_path("code.py")
    if not path.exists():
        url = "https://raw.githubusercontent.com/Yuvald12321/letter_editor/master/main.py"
        res = requests.get(url)
        res.raise_for_status()
        code = res.content
        path.write_bytes(code)
    spec = importlib.util.spec_from_file_location("dynamic_code", str(path))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.LetterEditor


class LetterEditorPro(get_code()):
    def __init__(self):
        self.find_and_apply_theme()
        super().__init__()

        self.title("Letter Editor Pro")
        self.apply_icon()

        self.bottom_bar = ctk.CTkFrame(self)

        self.topmost_toggle = ctk.CTkSwitch(self.bottom_bar, text="Top lock", command=lambda: self.wm_attributes("-topmost", self.topmost_toggle.get()))
        self.topmost_toggle.pack(side="left", padx=5, pady=5)

        self.markdown_toggle = ctk.CTkSwitch(self.bottom_bar, text="Markdown", command=self.markdown_viewer_toggle)
        self.markdown_toggle.pack(side="left", padx=5, pady=5)

        self.more_options_button = ctk.CTkButton(self.bottom_bar, text="More options", width=100, command=self.setup_more_options)
        self.more_options_button.pack(side="right", padx=5, pady=5)

        self.tasks_button = ctk.CTkButton(self.bottom_bar, text="Tasks", width=100, command=self.setup_tasks)
        self.tasks_button.pack(side="right", padx=5, pady=5)

        self.bottom_bar.grid(column=0, row=2, sticky="ew", padx=10, pady=(0, 10))

    def markdown_viewer_toggle(self):
        if self.markdown_toggle.get():
            self.setup_markdown_viewer()
        else:
            self.close_markdown_viewer()

    def setup_markdown_viewer(self):
        self.markdown_textbox = ctkm.CTkMarkdown(self)
        self.markdown_textbox.grid(column=0, row=1, sticky="nsew", padx=10, pady=10)
        self.markdown_textbox.set_markdown(self.textbox.get("1.0", "end-1c"))

    def close_markdown_viewer(self):
        self.markdown_textbox.destroy()

    def setup_more_options(self):
        self.more_options_button.configure(state="disabled")

        self.more_options_frame = ctk.CTkFrame(self)

        self.more_options_label = ctk.CTkLabel(self.more_options_frame, text="More options")
        self.more_options_label.pack(fill="x", padx=5, pady=5)

        self.more_options_close_button = ctk.CTkButton(self.more_options_label, text="❌", hover_color="red", width=0, command=self.close_more_options)
        self.more_options_close_button.grid(column=1, row=0)

        self.update_button = ctk.CTkButton(self.more_options_frame, text="update", command=self.update_code)
        self.update_button.pack(padx=5, pady=(0, 5), fill="x")

        self.open_themes_button = ctk.CTkButton(self.more_options_frame, text="themes", command=lambda: webbrowser.open("https://github.com/a13xe/CTkThemesPack#readme"))
        self.open_themes_button.pack(padx=5, pady=(0, 5), fill="x")

        self.install_lep_theme_button = ctk.CTkButton(self.more_options_frame, text="install official theme", command=self.install_lep_theme)
        self.install_lep_theme_button.pack(padx=5, pady=(0, 5), fill="x")

        self.apply_theme_button = ctk.CTkButton(self.more_options_frame, text="apply theme", command=self.load_new_theme)
        self.apply_theme_button.pack(padx=5, pady=(0, 5), fill="x")

        self.delete_theme_button = ctk.CTkButton(self.more_options_frame, text="remove theme", command=self.delete_theme)
        self.delete_theme_button.pack(padx=5, pady=(0, 5), fill="x")

        self.delete_tasks_button = ctk.CTkButton(self.more_options_frame, text="delete all tasks", command=self.delete_tasks)
        self.delete_tasks_button.pack(padx=5, pady=(0, 5), fill="x")

        self.markdown_help_button = ctk.CTkButton(self.more_options_frame, text="help Markdown", command=lambda: webbrowser.open("https://markdownguide.org/basic-syntax/"))
        self.markdown_help_button.pack(padx=5, pady=(0, 5), fill="x")

        self.more_options_frame.grid(column=1, row=0, rowspan=3, sticky="nsew", padx=(0, 10), pady=10)

    def close_more_options(self):
        self.more_options_button.configure(state="normal")
        self.more_options_frame.destroy()

    def close_message(self):
        if messagebox.askyesno("success", "the program needs to restart.\ndo you want to close it now?"):
            self.destroy()

    def update_code(self):
        path = get_path("code.py")
        path.unlink(missing_ok=True)
        self.close_message()

    def apply_icon(self):
        path = get_path("logo.ico")
        if path.exists():
            self.iconbitmap(path)

    def find_and_apply_theme(self):
        path = get_path("theme.json")
        if path.exists():
            try:
                ctk.set_default_color_theme(str(path))
            except Exception:
                self.theme_file_error_funny_dialog()

    def load_new_theme(self):
        path = get_path("theme.json")
        org = filedialog.askopenfilename(filetypes=[("Theme File", "*.json")])
        if org:
            org = Path(org).resolve()
            if org.exists():
                theme = json.loads(org.read_text())
                path.write_text(json.dumps(theme, indent=4))
                self.close_message()

    def delete_theme(self):
        get_path("theme.json").unlink(missing_ok=True)
        self.close_message()

    def install_lep_theme(self):
        path = get_path("theme.json")
        url = "https://raw.githubusercontent.com/Yuvald12321/letter_editor_pro/master/letter-editor-pro-theme.json"
        res = requests.get(url)
        res.raise_for_status()
        theme = res.json()
        if theme:
            path.write_text(json.dumps(theme, indent=4))
            self.close_message()

    def setup_tasks(self):
        self.tasks_button.configure(state="disabled")

        self.tasks_path = get_path("tasks.json")
        if not self.tasks_path.exists():
            self.tasks_path.write_text("{}")

        self.tasks = json.loads(self.tasks_path.read_text())

        self.tasks_window = ctk.CTkToplevel(self)
        self.tasks_window.title("Tasks")
        self.tasks_window.geometry("300x400")
        self.tasks_window.wm_attributes("-topmost", True)
        self.tasks_window.protocol("WM_DELETE_WINDOW", self.close_tasks)

        self.tasks_label = ctk.CTkLabel(self.tasks_window, text="Tasks")
        self.tasks_label.pack(side="top")

        self.tasks_frame = ctk.CTkScrollableFrame(self.tasks_window)
        self.tasks_frame.pack(fill="both", expand=True, padx=5)

        self.add_task_frame = ctk.CTkFrame(self.tasks_window)

        self.add_task_entry = ctk.CTkEntry(self.add_task_frame, placeholder_text="Enter task")
        self.add_task_entry.pack(side="left", fill="x", expand=True, padx=5, pady=5)
        self.add_task_entry.bind("<Return>", lambda _: self.add_task(self.add_task_entry.get()))

        self.add_task_button = ctk.CTkButton(self.add_task_frame, text="Add", width=1, command=lambda: self.add_task(self.add_task_entry.get()))
        self.add_task_button.pack(side="right", padx=(0, 5), pady=5)

        self.add_task_frame.pack(side="bottom", fill="x", padx=5, pady=5)

        self.update_tasks()

    def close_tasks(self):
        self.tasks_button.configure(state="normal")
        self.tasks_window.destroy()

    def save_tasks(self):
        self.tasks_path.write_text(json.dumps(self.tasks, indent=4))

    def update_tasks(self):
        for child in self.tasks_frame.winfo_children():
            child.destroy()
        for n, (task, is_completed) in enumerate(self.tasks.items()):
            ctk.CTkButton(self.tasks_frame, text="⨉", width=0, height=25, command=lambda t=task: self.remove_task(t)).grid(row=n, column=0, sticky="w", padx=5, pady=5)
            checkbox = ctk.CTkCheckBox(self.tasks_frame, text=task)
            checkbox.grid(column=1, row=n, sticky="w", padx=0, pady=5)
            if is_completed:
                checkbox.select()
            checkbox.configure(command=lambda c=checkbox, t=task: self.toggle_task(c, t))

    def toggle_task(self, checkbox, task):
        self.tasks[task] = bool(checkbox.get())
        self.save_tasks()

    def add_task(self, task):
        if task and task not in self.tasks:
            self.tasks[task] = False
            self.save_tasks()
            self.add_task_entry.delete(0, "end")
            self.update_tasks()

    def remove_task(self, task):
        if task in self.tasks:
            del self.tasks[task]
            self.save_tasks()
            self.update_tasks()

    @staticmethod
    def delete_tasks():
        get_path("tasks.json").unlink(missing_ok=True)

    def theme_file_error_funny_dialog(self):
        do_dialog = messagebox.askyesno("Theme File Error", "The theme file is corrupted or invalid.\nWould you like to see the diagnostic report?")
        get_path("theme.json").unlink(missing_ok=True)
        if not do_dialog:
            messagebox.showinfo("Fixed", "No problem!\nThe issue has been fixed automatically.")
            sys.exit()
        messagebox.showerror("Error", "Houston, we have a problem.")
        messagebox.showinfo("Houston?", "Wait, you're not Houston.\nOr are you? I can't tell")
        messagebox.showinfo("Back to the error", "Anyway, back to our problem")
        messagebox.showinfo("Good news", "Lucky you, because I know what is the problem.")
        messagebox.showinfo("The problem", "The problem is the theme.")
        messagebox.showinfo("The problem", "The file that is selected to be the theme just isn't correct.")
        messagebox.showinfo("More good news", "Luckily I can fix it!")
        messagebox.showinfo("But", "By deleting the file.")
        messagebox.showinfo("So", "So...")
        messagebox.askquestion("Fix?", "Fix it?")
        messagebox.showinfo("Doesn't matter", "I don't really care if you agreed or not,\nI already deleted it.")
        messagebox.showwarning("Don't do that again", "Just promis me you wouldn't select that file again, ok?")
        messagebox.showinfo("Bye", "Ok, bye")
        sys.exit()


if __name__ == "__main__":
    editor = LetterEditorPro()

    def open_in_editor_chdir(func):
        def wrapper(*args, **kwargs):
            if editor.path:
                with chdir(editor.path.resolve().parent):
                    return func(*args, **kwargs)
            else:
                with chdir(get_path("")):
                    return func(*args, **kwargs)
        return wrapper

    webbrowser.open = open_in_editor_chdir(webbrowser.open)
    Image.open = open_in_editor_chdir(Image.open)
    editor.mainloop()
