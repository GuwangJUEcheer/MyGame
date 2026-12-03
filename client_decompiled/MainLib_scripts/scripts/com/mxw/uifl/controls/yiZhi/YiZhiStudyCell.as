package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.SpiritColor;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.RotateComponent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class YiZhiStudyCell extends Sprite
   {
      
      private var _toolTip:MToolTip;
      
      private var _nameLabel:MLabel;
      
      private var _sellBtn:MLabel;
      
      private var _bg:DisplayObject;
      
      private var _position:int;
      
      private var _pickBtn:MLabel;
      
      private var _yiZhiData:YiZhiData;
      
      private var _icon:RotateComponent;
      
      public function YiZhiStudyCell(param1:YiZhiData, param2:int)
      {
         super();
         this._position = param2;
         if(param1)
         {
            this._yiZhiData = param1;
            this._yiZhiData.slot = this._position;
            this.createView();
         }
      }
      
      public function destroy() : void
      {
         if(this._icon)
         {
            this._icon.stop();
            this._icon = null;
         }
         if(this._toolTip)
         {
            this._toolTip.removeTip();
         }
         this._toolTip = null;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function createView() : void
      {
         this._bg = new UISwfMovieClipAgent("UISwf_yizhi_cellBg",true).mcIgnoreLoading;
         addChild(this._bg);
         var _loc1_:ByteArrayImage = new ByteArrayImage();
         _loc1_.data = this._yiZhiData.iconInfo;
         this._icon = new RotateComponent(_loc1_);
         this._icon.speed = this._yiZhiData.speed;
         this._icon.x = 3;
         this._icon.y = 3;
         addChild(this._icon);
         this._nameLabel = BaseUtil.getLabel("",this._yiZhiData.textColor);
         this._nameLabel.width = 62;
         this._nameLabel.adjustContent = false;
         this._nameLabel.align = "center";
         this._nameLabel.y = 24;
         this._nameLabel.text = this._yiZhiData.name;
         addChild(this._nameLabel);
         this._sellBtn = BaseUtil.getLabel(LangUtil.get("YIZHI_SELL_BUTTON_NAME"),UIConfig.UI_YELLOW);
         this._sellBtn.y = height - 24;
         this._sellBtn.x = 2;
         this._sellBtn.width = 58;
         this._sellBtn.adjustContent = false;
         this._sellBtn.buttonMode = this._sellBtn.useHandCursor = true;
         addChild(this._sellBtn);
         this._sellBtn.addEventListener(MouseEvent.CLICK,this.sellHandler);
         if(this._yiZhiData.color != SpiritColor.GRAY)
         {
            this._pickBtn = BaseUtil.getLabel(LangUtil.get("YIZHI_SHI_QU_BUTTON_NAME"),UIConfig.UI_YELLOW);
            this._pickBtn.y = this._sellBtn.y;
            this._pickBtn.x = 5;
            addChild(this._pickBtn);
            this._pickBtn.buttonMode = this._pickBtn.useHandCursor = true;
            this._pickBtn.addEventListener(MouseEvent.CLICK,this.pickHandler);
            this._sellBtn.align = "right";
         }
         else
         {
            this._sellBtn.align = "center";
         }
         this.setToolTip();
      }
      
      private function sellHandler(param1:MouseEvent) : void
      {
         API.client.requestSpirit_sellOne(this._position);
      }
      
      private function pickHandler(param1:MouseEvent) : void
      {
         API.client.requestSpirit_pickUpOne(this._position);
      }
      
      private function setToolTip() : void
      {
         this._toolTip = YiZhiTip.createToolTip(API.stage,this,this._yiZhiData);
      }
      
      public function get cellData() : YiZhiData
      {
         return this._yiZhiData;
      }
   }
}

