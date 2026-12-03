package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.MToolTipText;
   import com.mxw.uifl.buddy.BuddyMemeber;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class FriendItemRenderer extends Sprite implements ICellRenderer
   {
      
      private static const TEXT_COLOR:uint = 16777215;
      
      protected var _listData:ListData;
      
      protected var _data:BuddyMemeber;
      
      protected var _icon:PortraitHead;
      
      protected var _jobLanel:MLabel;
      
      private var _toolTip:MToolTip;
      
      protected var _nameLabel:MLabel;
      
      public var background:DisplayObject;
      
      protected var _levelLabel:MLabel;
      
      protected var _selected:Boolean;
      
      public function FriendItemRenderer()
      {
         super();
         this.createItem();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this.background.visible = this._selected;
         }
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.background.visible = true;
      }
      
      public function set data(param1:Object) : void
      {
         if(this._data != param1)
         {
            this._data = param1 as BuddyMemeber;
            if(this._icon)
            {
               this.removeChild(this._icon);
               this._icon = null;
            }
            if(this._data.face > 0)
            {
               this._icon = new PortraitHead(true,20,20,PortraitHead.TYPE_CHAR);
               this._icon.skin = this._data.face;
               this._icon.x = 15;
               this._icon.y = 13;
               addChild(this._icon);
            }
            if(Boolean(this._data.isPeiOu) && Boolean(WeddingWindowController.getInstance().Data) && WeddingWindowController.getInstance().Data.charId == this._data.id)
            {
               this._nameLabel.htmlText = "<font color=\'#fff000\'>" + LangUtil.get("FRIEND_FUQI") + "</font>" + this._data.name.toString();
            }
            else
            {
               this._nameLabel.text = this._data.name.toString();
            }
            this._jobLanel.text = this._data.level.toString();
            this._levelLabel.text = this._data.haoyoudu.toString();
            if(!this._toolTip)
            {
               this._toolTip = MToolTipText.createToolTip(API.stage,this._levelLabel,LangUtil.get("YOUHAODU_TIP"));
            }
            if(!this._data.isOnline)
            {
               this.filters = Style.getDisableFilter();
            }
            else
            {
               this.filters = [];
            }
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this.background.visible = false;
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      private function createItem() : void
      {
         var _loc1_:TextFormat = null;
         var _loc2_:DisplayObject = null;
         var _loc3_:Sprite = null;
         this._nameLabel = new MLabel();
         this._nameLabel.setSize(90,20);
         this._nameLabel.setPosition(25,2);
         this._nameLabel.adjustContent = false;
         addChild(this._nameLabel);
         this._jobLanel = new MLabel();
         this._jobLanel.setSize(75,20);
         this._jobLanel.setPosition(this._nameLabel.x + this._nameLabel.width,2);
         this._jobLanel.adjustContent = false;
         addChild(this._jobLanel);
         this._levelLabel = new MLabel();
         this._levelLabel.setSize(55,20);
         this._levelLabel.adjustContent = false;
         this._levelLabel.textFormat = _loc1_;
         this._levelLabel.setPosition(this._jobLanel.x + this._jobLanel.width,2);
         addChild(this._levelLabel);
         _loc1_ = new TextFormat();
         _loc1_.color = TEXT_COLOR;
         _loc1_.size = 12;
         _loc1_.align = TextFormatAlign.LEFT;
         this._nameLabel.textFormat = _loc1_;
         _loc1_.align = TextFormatAlign.CENTER;
         this._jobLanel.textFormat = this._levelLabel.textFormat = _loc1_;
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         _loc2_ = new MSelected_background1();
         _loc2_.height = 23;
         _loc3_ = new Sprite();
         _loc3_.graphics.beginFill(16777215,0);
         _loc3_.graphics.drawRect(0,0,_loc2_.width,_loc2_.height + 3);
         _loc3_.graphics.endFill();
         _loc2_.x = 2;
         _loc2_.y = 1;
         _loc3_.addChild(_loc2_);
         this.background = _loc3_;
         this.background.width = 246;
         this.addChildAt(this.background,0);
         this.background.visible = false;
         this._nameLabel.showTip = false;
         this._jobLanel.showTip = false;
         this._levelLabel.showTip = false;
         this._nameLabel.doubleClickEnabled = true;
         this._jobLanel.doubleClickEnabled = true;
         this._levelLabel.doubleClickEnabled = true;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
   }
}

