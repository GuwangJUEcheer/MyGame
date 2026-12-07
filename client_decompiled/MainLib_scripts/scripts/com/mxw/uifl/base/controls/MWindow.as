package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class MWindow extends Sprite
   {
      
      private var _startDragY:int = 29;
      
      private var m_dragManager:DragManager;
      
      private var _isSmallBackground:Boolean = false;
      
      private var _parentWindow:MWindow;
      
      protected var _isDrag:Boolean = true;
      
      public var titleBackground:DisplayObject;
      
      public var background:DisplayObject;
      
      public var minBtn:MButton3;
      
      private var _parentContainer:DisplayObjectContainer;
      
      private var _windowName:String;
      
      protected var dats:Array;
      
      private var _titleTextFormat:TextFormat;
      
      public var closeBtn:Sprite;
      
      protected var _subWindow:MWindow;
      
      public var titleTextField:DisplayObject;
      
      private var _isRespondESCKey:Boolean = true;
      
      public var maxBtn:MButton3;
      
      private var _titleTextFieldY:int = 5;
      
      public var isDestroy:Boolean = true;
      
      public function MWindow()
      {
         super();
         this.isDrag = true;
         this._titleTextFormat = new TextFormat();
         this._titleTextFormat.bold = true;
         this._titleTextFormat.size = 12;
         this._titleTextFormat.color = 15725823;
         this._titleTextFormat.letterSpacing = 0;
         this._titleTextFormat.font = LangUtil.get("COMMON_FONT");
         this.drawWindowLayout();
         this.m_dragManager = DragManager.getInstance();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddToStage);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onremoveFromStage);
      }
      
      public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:* = undefined;
         if(this.m_dragManager.dragData != null && !UIConfig.isEnableMove)
         {
            this.m_dragManager.removeDragDataProxy();
         }
         if(parent)
         {
            this._parentContainer = parent;
            this._parentContainer.removeChild(this);
         }
         if(this._parentWindow)
         {
            this._parentWindow.subWindow = null;
            this._parentWindow = null;
         }
         this._subWindow = null;
         if(this.isDestroy)
         {
            this._parentContainer = null;
            while(numChildren > 0)
            {
               _loc2_ = removeChildAt(0);
               if(_loc2_)
               {
                  _loc2_ = null;
               }
            }
            API.ui.content.destroyUIWindow(this._windowName);
         }
      }
      
      public function set isSetLetterSpacing(param1:Boolean) : void
      {
         this._titleTextFormat.letterSpacing = param1 ? 15 : 0;
         this.drawWindowLayout();
      }
      
      protected function onremoveFromStage(param1:Event) : void
      {
         API.resetFocus();
      }
      
      public function get isRespondESCKey() : Boolean
      {
         return this._isRespondESCKey;
      }
      
      protected function isDatReady() : Boolean
      {
         if(this.dats == null)
         {
            return true;
         }
         if(this.dats.length == 0)
         {
            return DatManager.getInstance().hasAllPreItemLoaded();
         }
         var _loc1_:int = 0;
         while(_loc1_ < this.dats.length)
         {
            if(!DatManager.getInstance().hasPreItemLoaded(this.dats[_loc1_]))
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      public function get windowName() : String
      {
         return this._windowName;
      }
      
      public function set isSmallBackground(param1:Boolean) : void
      {
         this._isSmallBackground = param1;
      }
      
      protected function drawWindowLayout() : void
      {
         var _loc1_:TextField = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._isSmallBackground)
         {
            this._titleTextFieldY = 3;
         }
         else
         {
            this._titleTextFieldY = 5;
         }
         if(this.titleBackground)
         {
            Sprite(this.titleBackground).mouseEnabled = Sprite(this.titleBackground).mouseChildren = false;
            this.titleBackground.x = 4;
            this.titleBackground.y = (29 - this.titleBackground.height) / 2;
            this.titleBackground.visible = false;
         }
         if(this.titleTextField)
         {
            if(this.titleTextField is TextField)
            {
               _loc1_ = this.titleTextField as TextField;
               _loc1_.height = 18;
               _loc1_.y = this._titleTextFieldY;
               _loc1_.mouseEnabled = false;
               _loc1_.mouseWheelEnabled = false;
               _loc1_.selectable = false;
               _loc1_.autoSize = TextFieldAutoSize.LEFT;
               _loc1_.multiline = false;
               _loc1_.wordWrap = false;
               _loc1_.filters = BaseUtil.getGlowFilter();
               _loc1_.type = TextFieldType.DYNAMIC;
               _loc2_ = this.background ? int(this.background.width) : int(width);
               this.titleTextField.x = _loc2_ - this.titleTextField.width >> 1;
               if(this._titleTextFormat)
               {
                  _loc1_.setTextFormat(this._titleTextFormat);
                  _loc1_.defaultTextFormat = this._titleTextFormat;
                  if(this._titleTextFormat.letterSpacing == 15)
                  {
                     this.titleTextField.x += 8;
                  }
               }
            }
         }
         if(this.closeBtn)
         {
            if(this.background)
            {
               _loc3_ = this.background ? int(this.background.width) : int(width);
               this.closeBtn.x = Math.round(_loc3_ - this.closeBtn.width - 6);
               this.closeBtn.y = this._titleTextFieldY + 1;
            }
            this.closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseBtnClick);
         }
         this.isDrag = this._isDrag;
      }
      
      public function initWindow() : void
      {
      }
      
      protected function onAddToStage(param1:Event) : void
      {
         this.initWindow();
         this.loadDat();
      }
      
      public function set subWindow(param1:MWindow) : void
      {
         this._subWindow = param1;
      }
      
      public function resize() : void
      {
         this.setLocationCenter();
      }
      
      public function set windowName(param1:String) : void
      {
         this._windowName = param1;
      }
      
      private function onDataCompelete(param1:DatManagerEvent) : void
      {
         if(param1.datType == "Item")
         {
            if(this.isDatReady())
            {
               ProgressView.hideProgress(this);
               DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
               this.onDatReady();
            }
         }
      }
      
      public function set isRespondESCKey(param1:Boolean) : void
      {
         this._isRespondESCKey = param1;
      }
      
      public function set title(param1:String) : void
      {
         if(this.titleTextField)
         {
            TextField(this.titleTextField).text = param1 || "";
         }
         this.drawWindowLayout();
      }
      
      public function set startDragY(param1:int) : void
      {
         this._startDragY = param1;
      }
      
      public function set titleTextFieldY(param1:int) : void
      {
         this._titleTextFieldY = param1;
         this.drawWindowLayout();
      }
      
      protected function onMouseUpHandler(param1:MouseEvent) : void
      {
         PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         this.stopDrag();
      }
      
      protected function onDatReady() : void
      {
      }
      
      public function get subWindow() : MWindow
      {
         return this._subWindow;
      }
      
      public function get parentWindow() : MWindow
      {
         return this._parentWindow;
      }
      
      public function get title() : String
      {
         return TextField(this.titleTextField).text;
      }
      
      private function loadDat() : void
      {
         if(!this.isDatReady())
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
            ProgressView.showProgress(this);
         }
         else
         {
            this.onDatReady();
         }
      }
      
      protected function onMouseDownHandler(param1:MouseEvent) : void
      {
         if(param1.target is MButton)
         {
            return;
         }
         this.bringToTop();
         if(param1.target != this.closeBtn)
         {
            if(mouseY < this._startDragY && this._startDragY > 0)
            {
               this.startDrag(false,new Rectangle(0,0,Config.STAGE_WIDTH - this.width,Config.STAGE_HEIGHT - 30));
            }
            else if(this._startDragY == 0)
            {
               this.startDrag(false,new Rectangle(0,0,Config.STAGE_WIDTH - this.width,Config.STAGE_HEIGHT - 30));
            }
         }
         PopUpMananger.stage.addEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
      }
      
      public function get startDragY() : int
      {
         return this._startDragY;
      }
      
      protected function bringToTop() : void
      {
         API.ui.content.bringMWindowToTop(this);
      }
      
      public function setLocationCenter(param1:Boolean = true, param2:Boolean = true) : void
      {
         y = Math.round(param2 ? Config.STAGE_HEIGHT - height >> 1 : y);
         if(this._subWindow)
         {
            this._subWindow.x = Config.STAGE_WIDTH - width - this._subWindow.width >> 1;
            x = this._subWindow.x + this._subWindow.width + 1;
            this._subWindow.y = y;
         }
         else
         {
            x = Math.round(param1 ? Config.STAGE_WIDTH - width >> 1 : x);
         }
      }
      
      public function set parentContainer(param1:DisplayObjectContainer) : void
      {
         this._parentContainer = param1;
      }
      
      public function set parentWindow(param1:MWindow) : void
      {
         this._parentWindow = param1;
      }
      
      public function set isDrag(param1:Boolean) : void
      {
         this._isDrag = param1;
         if(!this.background)
         {
            return;
         }
         if(param1)
         {
            addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDownHandler,false,0,true);
         }
         else
         {
            removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDownHandler);
         }
      }
      
      public function get parentContainer() : DisplayObjectContainer
      {
         return this._parentContainer;
      }
   }
}

