// Import all component controllers
import { application } from "controllers/application"

// Admin UI Components
import DragDropController from "./controllers/drag_drop_controller"
import LivePreviewController from "./controllers/live_preview_controller"
import ColorPickerController from "./controllers/color_picker_controller"
import ModalController from "./controllers/modal_controller"
import DropdownController from "./controllers/dropdown_controller"
import ChartController from "./controllers/chart_controller"
import DataTableController from "./controllers/data_table_controller"
import ImageUploaderController from "./controllers/image_uploader_controller"
import ThemeEditorController from "./controllers/theme_editor_controller"

// Register all controllers with Stimulus
application.register("drag-drop", DragDropController)
application.register("live-preview", LivePreviewController)
application.register("color-picker", ColorPickerController)
application.register("modal", ModalController)
application.register("dropdown", DropdownController)
application.register("chart", ChartController)
application.register("data-table", DataTableController)
application.register("image-uploader", ImageUploaderController)
application.register("theme-editor", ThemeEditorController)