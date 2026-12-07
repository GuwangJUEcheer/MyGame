package com.mxw.uifl.controls
{
   import com.mxw.common.tools.JobTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.display.MSprite;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class SelectPlayerWindowCell extends MSprite
   {
      
      private var profession:MLabel;
      
      private var level:TextField;
      
      public var titleBackground:DisplayObject;
      
      private var _name:MLabel;
      
      private var value:*;
      
      public var selectCell:Sprite;
      
      public function SelectPlayerWindowCell()
      {
         super();
         this.init();
      }
      
      override public function get height() : Number
      {
         return 21;
      }
      
      public function set contentBold(param1:Boolean) : void
      {
      }
      
      public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            buttonMode = true;
            this.value = param1;
            this._name.text = param1.charName;
            this.level.text = param1.charLevel;
            this.profession.text = JobTool.getJobName(param1.jobId);
         }
      }
      
      public function removeData() : void
      {
         this.value = null;
         this._name.text = "";
         this.level.text = "";
         this.profession.text = "";
      }
      
      private function onOut(param1:MouseEvent) : void
      {
         this.selectCell.visible = false;
      }
      
      private function init() : void
      {
         this.titleBackground = new MTextInput_background();
         this.titleBackground.x = 0;
         this.titleBackground.y = 0;
         this.titleBackground.width = 265;
         this.titleBackground.height = 21;
         addChild(this.titleBackground);
         mouseChildren = false;
         this.selectCell = new MSelected_background1();
         this.selectCell.x = 0;
         this.selectCell.y = 1;
         this.selectCell.width = 265;
         this.selectCell.height = 19;
         addChild(this.selectCell);
         this.selectCell.visible = this.selectCell.mouseEnabled = false;
         this._name = BaseUtil.getLabel("",2003199,true);
         this._name.align = TextFieldAutoSize.CENTER;
         this.setLabel(this._name,2,2,137,18);
         this.profession = BaseUtil.getLabel("",1048575,true);
         this.profession.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.profession,188,2,58,18);
         this.level = new TextField();
         this.level.x = 144;
         this.level.y = 2;
         this.level.width = 44;
         this.level.height = 18;
         this.level.autoSize = TextFieldAutoSize.CENTER;
         this.level.mouseEnabled = this.level.selectable = false;
         addChild(this.level);
         this.level.textColor = 1048575;
         this.level.filters = BaseUtil.getGlowFilter();
         this.addEventListener(MouseEvent.ROLL_OVER,this.onOver);
         this.addEventListener(MouseEvent.ROLL_OUT,this.onOut);
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      public function set textFormat(param1:TextFormat) : void
      {
      }
      
      public function getCellValue() : *
      {
         return this.value;
      }
      
      private function onOver(param1:MouseEvent) : void
      {
         this.selectCell.visible = true;
      }
   }
}

