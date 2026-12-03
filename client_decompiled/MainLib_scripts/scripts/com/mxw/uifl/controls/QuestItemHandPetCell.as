package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class QuestItemHandPetCell extends Sprite
   {
      
      private var selectedBg:Sprite;
      
      private var overBg:Sprite;
      
      private var _data:Object;
      
      private var levelText:TextField;
      
      private var nameText:TextField;
      
      private var _selected:Boolean;
      
      public function QuestItemHandPetCell()
      {
         super();
         this.createUI();
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         this.overBg.visible = true;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         this.nameText.text = param1.name + "(" + PetAptitude.getApitudeName(param1.aptitude) + ")";
         this.levelText.text = param1.level + CN.QUEST_ITEMHAND_PETCELL;
      }
      
      private function __onMouseOut(param1:MouseEvent) : void
      {
         this.overBg.visible = false;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         if(param1)
         {
            if(!contains(this.selectedBg))
            {
               addChild(this.selectedBg);
            }
         }
         else if(contains(this.selectedBg))
         {
            removeChild(this.selectedBg);
         }
      }
      
      private function createUI() : void
      {
         var _loc1_:Sprite = new Sprite();
         _loc1_.graphics.beginFill(0,0.1);
         _loc1_.graphics.drawRect(0,0,195,18);
         _loc1_.graphics.endFill();
         addChild(_loc1_);
         this.selectedBg = new MSelected_background1();
         this.selectedBg.width = 195;
         this.selectedBg.height = 18;
         this.overBg = new MSelected_background1();
         this.overBg.width = 195;
         this.overBg.height = 18;
         this.overBg.visible = false;
         this.overBg.mouseChildren = this.overBg.mouseEnabled = false;
         addChild(this.overBg);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.align = TextFormatAlign.CENTER;
         _loc2_.color = 16777215;
         this.nameText = new TextField();
         this.nameText.width = 115;
         this.nameText.height = 18;
         this.nameText.selectable = false;
         this.nameText.multiline = false;
         this.nameText.setTextFormat(_loc2_);
         this.nameText.defaultTextFormat = _loc2_;
         this.nameText.filters = BaseUtil.getGlowFilter();
         addChild(this.nameText);
         this.levelText = new TextField();
         this.levelText.width = 80;
         this.levelText.height = 18;
         this.levelText.selectable = false;
         this.levelText.multiline = false;
         this.levelText.setTextFormat(_loc2_);
         this.levelText.defaultTextFormat = _loc2_;
         this.levelText.filters = BaseUtil.getGlowFilter();
         this.levelText.x = this.nameText.width;
         addChild(this.levelText);
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
      }
   }
}

