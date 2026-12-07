package com.mxw.uifl.controls.component
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextFormat;
   
   public class CommonItemRenderer extends Sprite implements ICellRenderer
   {
      
      protected var _height:Number;
      
      protected var _width:Number;
      
      protected var _data:Object;
      
      protected var _background:DisplayObject;
      
      private var _overSkin:Class;
      
      protected var _listData:ListData;
      
      protected var _toolTip:MToolTipText;
      
      protected var _selected:Boolean;
      
      public function CommonItemRenderer(param1:Number, param2:Number, param3:Class = null)
      {
         super();
         this._overSkin = param3;
         if(this._overSkin == null)
         {
            this._overSkin = MSelected_background1;
         }
         this._width = param1;
         this._height = param2;
         this.createItem();
      }
      
      protected function destroyTip() : void
      {
         if(Boolean(this._toolTip) && Boolean(this._toolTip.parent))
         {
            this._toolTip.parent.removeChild(this._toolTip);
         }
         this._toolTip = null;
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         if(param1)
         {
            this._data = param1;
         }
      }
      
      protected function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this._background.visible = false;
         }
         if(this._toolTip)
         {
            this._toolTip.visible = false;
         }
      }
      
      protected function overHandler(param1:MouseEvent) : void
      {
         this._background.visible = true;
         if(this._toolTip)
         {
            this.positionTip();
            this._toolTip.visible = true;
         }
      }
      
      protected function clickHandler(param1:MouseEvent) : void
      {
      }
      
      protected function cretateLabel(param1:Number, param2:Number, param3:uint = 16777215) : MLabel
      {
         var _loc4_:MLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.showTip = false;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.size = 12;
         _loc5_.align = "center";
         _loc5_.color = param3;
         _loc4_.textFormat = _loc5_;
         _loc4_.setSize(param1,20);
         _loc4_.setPosition(param2,0);
         _loc4_.doubleClickEnabled = true;
         addChild(_loc4_);
         return _loc4_;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      protected function createItem() : void
      {
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         addEventListener(MouseEvent.CLICK,this.clickHandler,false,0,true);
         this._background = new this._overSkin();
         this._background.width = this._width;
         this._background.height = this._height;
         this.addChildAt(this._background,0);
         this._background.visible = false;
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this._background.visible = this._selected;
         }
      }
      
      protected function positionTip() : void
      {
         var _loc1_:Point = null;
         _loc1_ = new Point();
         _loc1_ = localToGlobal(_loc1_);
         this._toolTip.x = _loc1_.x - this._toolTip.width;
         this._toolTip.y = _loc1_.y - 4;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      protected function createTip() : void
      {
         if(!this._toolTip)
         {
            this._toolTip = new MToolTipText();
            API.stage.addChild(this._toolTip);
            this._toolTip.visible = false;
         }
      }
   }
}

