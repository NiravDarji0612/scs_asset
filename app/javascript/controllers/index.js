import { application } from "controllers/application"
import KanbanController         from "controllers/kanban_controller"
import FlashController          from "controllers/flash_controller"
import DropdownController       from "controllers/dropdown_controller"
import TimerController          from "controllers/timer_controller"
import SidebarController        from "controllers/sidebar_controller"
import CommandPaletteController from "controllers/command_palette_controller"
import DrawerController         from "controllers/drawer_controller"
import ModalController          from "controllers/modal_controller"
import TabsController           from "controllers/tabs_controller"

application.register("kanban",          KanbanController)
application.register("flash",           FlashController)
application.register("dropdown",        DropdownController)
application.register("timer",           TimerController)
application.register("sidebar",         SidebarController)
application.register("command-palette", CommandPaletteController)
application.register("drawer",          DrawerController)
application.register("modal",           ModalController)
application.register("tabs",            TabsController)
