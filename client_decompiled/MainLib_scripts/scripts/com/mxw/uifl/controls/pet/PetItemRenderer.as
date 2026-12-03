package com.mxw.uifl.controls.pet
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoPet;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class PetItemRenderer extends Sprite implements ICellRenderer
   {
      
      private static const TEXT_COLOR:uint = 16777215;
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var _nameLabel:MLabel;
      
      public var background:DisplayObject;
      
      private var _levelLabel:MLabel;
      
      private var _iocn:DisplayObject;
      
      private var _selected:Boolean;
      
      public function PetItemRenderer()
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
      
      private function getIocn(param1:int) : DisplayObject
      {
         var _loc2_:DisplayObject = null;
         if(param1 == CocoPet.STATUS_SUMMON)
         {
            _loc2_ = BaseUtil.getImageText(CN.PET_ICON_FU);
         }
         else if(param1 == CocoPet.STATUS_ATTACK)
         {
            _loc2_ = BaseUtil.getImageText(CN.PET_ICON_FIGHT);
         }
         return _loc2_;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         if(this._data != param1)
         {
            this._data = param1;
            if(this._iocn)
            {
               this.removeChild(this._iocn);
               this._iocn = null;
            }
            this._iocn = this.getIocn(this._data.status);
            if(this._iocn)
            {
               this._iocn.x = 8;
               this._iocn.y = 2;
               this.addChild(this._iocn);
            }
            if(String(this._data.name))
            {
               this._nameLabel.text = this._data.name.toString();
               if(this._data.name == CN.PETWINDOW_KUO_ZHAN_SHOU_LAN)
               {
                  this._nameLabel.color = 16711680;
               }
               else if(this._data.hasOwnProperty("aptitude"))
               {
                  if(this._data.hasOwnProperty("isWeiShou"))
                  {
                     this._nameLabel.color = PetAptitude.getApitudeColor(this._data.aptitude,this._data.isWeiShou);
                  }
                  else
                  {
                     this._nameLabel.color = PetAptitude.getApitudeColor(this._data.aptitude);
                  }
               }
               else
               {
                  this._nameLabel.color = 16777215;
               }
            }
            else
            {
               this._nameLabel.text = "" + this._data.id;
            }
            this._levelLabel.text = this._data.level == 0 ? "" : this._data.level.toString();
            this.addChild(this._nameLabel);
            this.addChild(this._levelLabel);
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.background.visible = true;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this.background.visible = false;
         }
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
      
      private function createItem() : void
      {
         var _loc2_:DisplayObject = null;
         this._iocn = new Sprite();
         this._iocn.x = 5;
         this._iocn.y = 2;
         addChild(this._iocn);
         this._nameLabel = new MGlowLabel();
         this._nameLabel.setSize(105,20);
         this._nameLabel.setPosition(25,2);
         this._nameLabel.adjustContent = false;
         this._nameLabel.enableScrollText = false;
         addChild(this._nameLabel);
         this._levelLabel = new MGlowLabel();
         this._levelLabel.setSize(25,20);
         this._levelLabel.adjustContent = false;
         this._levelLabel.setPosition(this._nameLabel.x + this._nameLabel.width,2);
         addChild(this._levelLabel);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = TEXT_COLOR;
         _loc1_.size = 12;
         _loc1_.align = TextFormatAlign.LEFT;
         this._nameLabel.textFormat = _loc1_;
         _loc1_ = new TextFormat();
         _loc1_.color = TEXT_COLOR;
         _loc1_.size = 12;
         _loc1_.align = TextFormatAlign.CENTER;
         this._levelLabel.textFormat = _loc1_;
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         _loc2_ = new MSelected_background1();
         _loc2_.height = 20;
         _loc2_.width = 152;
         _loc2_.y = 2;
         _loc2_.x = 2;
         addChild(_loc2_);
         this.background = _loc2_;
         this.addChildAt(this.background,0);
         this.background.visible = false;
         this._nameLabel.showTip = false;
         this._levelLabel.showTip = false;
         this._nameLabel.doubleClickEnabled = true;
         this._levelLabel.doubleClickEnabled = true;
      }
   }
}

