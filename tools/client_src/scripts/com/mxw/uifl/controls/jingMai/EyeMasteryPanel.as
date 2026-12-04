package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;

   /**
    * The rows the 写轮眼 window's 三大瞳术掌握 tab adds under the stage bars: 闪避 and 暴击 (against the game's cap of 500), the 精魄 eaten past the
    * full bar against the limit, and what those 精魄 have added (攻击, 防御, 生命). The tab makes the character window taller to fit
    * them and moves the controls under the stage bars down; any other tab puts everything back.
    */
   public class EyeMasteryPanel extends Sprite
   {

      public static const MASTERY_TAB_INDEX:int = 14;

      private static const BAR_CLASS:String = "MBarExpF";

      private static const LINE_CLASS:String = "LineHPicF";

      private static const SKIN_CLASS:String = "MPane_background";

      private static const CONTENT_CLASS:String = "MYellow_background";

      private static const CHAR_WINDOW_CLASS:String = "CharWindow";

      private static const ROWS:int = 3;

      private static const LABELS:Array = [["闪避","暴击","吞噬精魄"],["吞噬攻击","吞噬防御","吞噬生命"]];

      private static const BAR_WIDTH:int = 121;

      private static const CAP:int = 500;

      private static const DETAIL_SKIN_MIN_Y:int = 100;

      private static const DETAIL_SKIN_HEIGHT:int = 155;

      private static const TONGSHU_WIDTH:int = 421;

      private static const TONGSHU_HEIGHT:int = 367;

      private static const CHAR_WINDOW_WIDTH:int = 517;

      private static const CHAR_WINDOW_HEIGHT:int = 440;

      private static const CHAR_CONTENT_TOP:int = 38;

      private static var _status:Object;

      private static var _panels:Dictionary = new Dictionary(true);

      private var _window:Sprite;

      private var _bars:Array = [];

      private var _usable:Boolean = false;

      private var _tall:Boolean = false;

      private var _onMasteryTab:Boolean = false;

      private var _lineY:Number;

      private var _delta:Number;

      private var _movedFrom:Dictionary = new Dictionary();

      public function EyeMasteryPanel(window:Sprite)
      {
         super();
         this._window = window;
         this.measure();
         window.addChild(this);
         window.addEventListener(Event.REMOVED,this.onWindowRemoved);
         window.addEventListener(Event.ADDED,this.onWindowAdded);
         this.visible = false;
      }

      /** The window shows tab `index`; the rows are only for the player's own window on the last tab. */
      public static function onTab(window:Sprite, index:int) : void
      {
         var panel:EyeMasteryPanel = _panels[window];
         if(panel == null)
         {
            panel = new EyeMasteryPanel(window);
            _panels[window] = panel;
         }
         panel._onMasteryTab = index == MASTERY_TAB_INDEX && !window["readOnly"];
         panel.setActive(panel._onMasteryTab);
         panel.show(_status);
      }

      public static function onStatus(status:Object) : void
      {
         var panel:EyeMasteryPanel = null;
         _status = status;
         for each(panel in _panels)
         {
            panel.show(status);
         }
      }

      private static function childrenOf(container:Sprite, className:String) : Array
      {
         var found:Array = [];
         var index:int = 0;
         while(index < container.numChildren)
         {
            if(getQualifiedClassName(container.getChildAt(index)) == className)
            {
               found.push(container.getChildAt(index));
            }
            index++;
         }
         return found;
      }

      /** The label the window puts just before each of its bars. */
      private function labelOf(bar:DisplayObject) : DisplayObject
      {
         return this._window.getChildAt(this._window.getChildIndex(bar) - 1);
      }

      private function measure() : void
      {
         var bars:Array = childrenOf(this._window,BAR_CLASS);
         var lines:Array = childrenOf(this._window,LINE_CLASS);
         var rowStep:Number = NaN;
         var columnX:Array = [];
         var columnLabelWidth:Array = [];
         var barOffset:Number = NaN;
         var column:int = 0;
         var row:int = 0;
         var bar:MBar = null;
         if(bars.length < 9 || lines.length != 1)
         {
            return;
         }
         rowStep = bars[1].y - bars[0].y;
         columnX = [this.labelOf(bars[0]).x,this.labelOf(bars[4]).x];
         columnLabelWidth = [bars[0].x - columnX[0],bars[4].x - columnX[1]];
         barOffset = bars[0].y - this.labelOf(bars[0]).y;
         this._lineY = lines[0].y;
         this._delta = ROWS * rowStep;
         while(column < 2)
         {
            row = 0;
            while(row < ROWS)
            {
               bar = this.createBar(LABELS[column][row],columnLabelWidth[column]);
               bar.x = columnX[column];
               bar.y = this._lineY + row * rowStep + barOffset;
               this._bars.push(bar);
               row++;
            }
            column++;
         }
         this._usable = true;
      }

      /** A bar like the window's own, whose bar part starts where the original bar of the same column starts. */
      private function createBar(label:String, labelWidth:Number) : MBar
      {
         var bar:MBar = new MBarExpF();
         var format:TextFormat = new TextFormat();
         bar.labelText = label;
         addChild(bar);
         bar.width = BAR_WIDTH;
         format.color = UIConfig.UI_ORANGE;
         format.bold = false;
         format.font = LangUtil.get("COMMON_FONT");
         bar.labelFormat = format;
         bar.setLabelWidth(labelWidth);
         return bar;
      }

      private function setActive(active:Boolean) : void
      {
         if(!this._usable)
         {
            return;
         }
         this.visible = active;
         if(active != this._tall)
         {
            this._tall = active;
            this.makeRoom(active);
         }
      }

      /** A taller window and tab, with everything from the separator line down moved to make room for the rows. */
      private function makeRoom(tall:Boolean) : void
      {
         this.moveLowerControls(tall);
         Object(this._window).setSize(TONGSHU_WIDTH,TONGSHU_HEIGHT + (tall ? this._delta : 0));
         this.fitDetailSkin();
         this._window.addEventListener(Event.ENTER_FRAME,this.onNextFrame);
         this.fitCharWindow(tall);
      }

      /** The character window around the tab; a tab that is not on it yet is fitted when it is added. */
      private function fitCharWindow(tall:Boolean) : void
      {
         var charWindow:Sprite = this._window.parent != null ? this._window.parent.parent as Sprite : null;
         var height:Number = CHAR_WINDOW_HEIGHT + (tall ? this._delta : 0);
         if(charWindow != null && getQualifiedClassName(charWindow).indexOf(CHAR_WINDOW_CLASS) >= 0)
         {
            Object(charWindow).setSize(CHAR_WINDOW_WIDTH,height);
            this.fitContentBackground(charWindow,height);
         }
      }

      private function moveLowerControls(down:Boolean) : void
      {
         var child:DisplayObject = null;
         var index:int = 0;
         var moved:* = null;
         if(down)
         {
            while(index < this._window.numChildren)
            {
               child = this._window.getChildAt(index);
               if(child != this && child.y >= this._lineY - 1)
               {
                  this._movedFrom[child] = child.y;
                  child.y += this._delta;
               }
               index++;
            }
            return;
         }
         for(moved in this._movedFrom)
         {
            moved.y = this._movedFrom[moved];
            delete this._movedFrom[moved];
         }
      }

      private function fitDetailSkin() : void
      {
         var skin:DisplayObject = null;
         for each(skin in childrenOf(this._window,SKIN_CLASS))
         {
            if(skin.y > DETAIL_SKIN_MIN_Y)
            {
               skin.height = DETAIL_SKIN_HEIGHT + (this._tall ? this._delta : 0);
            }
         }
      }

      private function fitContentBackground(charWindow:Sprite, windowHeight:Number) : void
      {
         var backgrounds:Array = childrenOf(charWindow,CONTENT_CLASS);
         var background:DisplayObject = backgrounds.length == 1 ? backgrounds[0] : null;
         if(background != null)
         {
            background.height = windowHeight - (CHAR_WINDOW_WIDTH - background.width) / 2 - CHAR_CONTENT_TOP;
         }
      }

      /** The window's own layout pass runs after setSize and puts the detail skin back to its old height. */
      private function onNextFrame(event:Event) : void
      {
         this._window.removeEventListener(Event.ENTER_FRAME,this.onNextFrame);
         this.fitDetailSkin();
      }

      private function onWindowAdded(event:Event) : void
      {
         if(event.target == this._window)
         {
            if(this._onMasteryTab)
            {
               this.setActive(true);
            }
            this.fitCharWindow(this._tall);
         }
      }

      private function onWindowRemoved(event:Event) : void
      {
         if(event.target == this._window && this._tall)
         {
            this._tall = false;
            this.visible = false;
            this.makeRoom(false);
         }
      }

      public function show(status:Object) : void
      {
         if(!this._usable)
         {
            return;
         }
         if(status == null)
         {
            this._bars[0].setData(0,CAP);
            return;
         }
         this._bars[0].setData(status.evasion,CAP);
         this._bars[1].setData(status.critical,CAP);
         this._bars[2].setData(status.eaten,status.limit);
         this._bars[3].setData(status.eaten,status.limit,"+" + status.attack);
         this._bars[4].setData(status.eaten,status.limit,"+" + status.defence);
         this._bars[5].setData(status.eaten,status.limit,"+" + status.life);
      }
   }
}
