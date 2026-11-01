import os
import time


def main_menu_choice(choice):
    if choice == 4:
        return (os.system("cls"),
            print("A bientôt."),
            time.sleep(2),
            os.abort()
            )
    elif choice == 3:
        return(3)
    elif choice == 2:
        return(2)
    elif choice == 1:
        return(1)
    
