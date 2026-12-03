package com.mxw.uifl.controls.char
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class CharInfoCell extends Sprite
   {
      
      public var mInfoText:MLabel;
      
      public var addAllPointBtn:MButton3;
      
      public var basePoints:int;
      
      public var tempPoints:int;
      
      public var minusAllPointBtn:MButton3;
      
      public var infoLabel:TextField;
      
      public var background:Sprite;
      
      public var addPointBtn:MButton3;
      
      public var mInfoLabel:MLabel;
      
      public var infoText:TextField;
      
      public var minusPointBtn:MButton3;
      
      public function CharInfoCell()
      {
         super();
         this.mInfoLabel = BaseUtil.getLabel("-");
         this.mInfoLabel.adjustContent = false;
         addChild(this.mInfoLabel);
         this.mInfoText = BaseUtil.getLabel("-");
         this.mInfoText.adjustContent = false;
         addChild(this.mInfoText);
         this.infoLabel.text = "";
         this.infoText.text = "";
         this.infoText.visible = false;
         this.infoLabel.visible = false;
         if(this.addAllPointBtn)
         {
            this.addAllPointBtn.enabled = false;
         }
         if(this.addPointBtn)
         {
            this.addPointBtn.enabled = false;
         }
         if(this.minusPointBtn)
         {
            this.minusPointBtn.enabled = false;
         }
         if(this.minusAllPointBtn)
         {
            this.minusAllPointBtn.selected = true;
            this.minusAllPointBtn.enabled = false;
         }
      }
      
      public function init(param1:String, param2:int = 0, param3:int = 10, param4:uint = 16565145, param5:uint = 16777215) : void
      {
         this.mInfoLabel.text = param1;
         this.mInfoLabel.width = param3;
         this.mInfoLabel.color = param4;
         if(param2 > 0)
         {
            if(this.background)
            {
               this.background.width = param2 - param3;
            }
            if(this.infoText)
            {
               this.mInfoText.width = param2 - this.mInfoLabel.width - 5;
            }
            this.mInfoText.width = param2 - param3;
         }
         this.mInfoText.color = param5;
         this.mInfoText.x = this.mInfoLabel.width;
      }
      
      public function set text(param1:String) : void
      {
         this.mInfoText.text = param1;
      }
      
      public function get text() : String
      {
         return this.mInfoText.text;
      }
      
      public function setToolTip(param1:String) : void
      {
         param1 = "<font color=\"#ff0000\">" + param1 + "</font><br/>" + CN.CHAR_WASH_POINT_TIP;
         MToolTipText.createToolTip(stage,this.mInfoLabel,param1);
         if(this.addAllPointBtn)
         {
            MToolTipText.createToolTip(stage,this.addAllPointBtn,CN.replaceString(CN.CHAR_ADD_ALL_POINT_TIP,this.mInfoLabel.text));
         }
         if(this.addPointBtn)
         {
            MToolTipText.createToolTip(stage,this.addPointBtn,CN.replaceString(CN.CHAR_ADD_POINT_TIP,this.mInfoLabel.text));
         }
         if(this.minusPointBtn)
         {
            MToolTipText.createToolTip(stage,this.minusPointBtn,CN.CHAR_MINUS_POINT_TIP);
         }
         if(this.minusAllPointBtn)
         {
            MToolTipText.createToolTip(stage,this.minusAllPointBtn,CN.CHAR_MINUS_ALL_POINT_TIP);
         }
      }
      
      public function setInputTextWidth() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         this.mInfoText.textFormat = _loc1_;
      }
   }
}

