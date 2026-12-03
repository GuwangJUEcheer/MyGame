package com.mxw.uifl.controls.familly
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class FamillyListItemRenderer extends CommonItemRenderer
   {
      
      private var _zhuZHangLable:MLabel;
      
      private var _zongHeLabel:MLabel;
      
      private var _zhuQiLabel:MLabel;
      
      private var _renShuLabel:MLabel;
      
      private var _killBossLabel:MLabel;
      
      private var _jiaHuiIcon:Sprite;
      
      private var _nameLabel:MLabel;
      
      public function FamillyListItemRenderer()
      {
         super(569,23);
      }
      
      override protected function clickHandler(param1:MouseEvent) : void
      {
         super.clickHandler(param1);
         var _loc2_:Point = new Point(param1.stageX,param1.stageY);
         FamillyManager.getInstance().showMenu(_loc2_,FamillyManager.famillyListMenuNames,FamillyManager.FAMILLY_LIST);
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 55;
         _loc1_ += _loc2_ + 2;
         _loc2_ = 80;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_BLUE);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 82;
         this._zhuZHangLable = cretateLabel(_loc2_,_loc1_,UIConfig.UI_GREEN);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 69;
         this._renShuLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 69;
         this._zongHeLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 105;
         this._zhuQiLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_ZHI_SE);
         _loc1_ += _loc2_ + 2;
         _loc2_ = 100;
         this._killBossLabel = cretateLabel(_loc2_,_loc1_);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         if(_data.channelId < 0)
         {
            this._zhuZHangLable.color = 13421772;
            destroyTip();
         }
         else
         {
            this._zhuZHangLable.color = UIConfig.UI_GREEN;
            createTip();
            _toolTip.text = "[" + _data.channelId + CN.COMMON_XIAN + "]" + _data.leader;
         }
         if(Boolean(this._jiaHuiIcon) && Boolean(this._jiaHuiIcon.parent))
         {
            removeChild(this._jiaHuiIcon);
            this._jiaHuiIcon = null;
         }
         this._jiaHuiIcon = PicTool.getJiaHuiPic(_data.flagStyle);
         this._jiaHuiIcon.scaleX = this._jiaHuiIcon.scaleY = 20 / 42;
         this._jiaHuiIcon.x = 14;
         this._jiaHuiIcon.y = 3;
         addChild(this._jiaHuiIcon);
         this._nameLabel.text = _data.name;
         this._zhuZHangLable.text = _data.leader;
         this._renShuLabel.text = _data.memberCount + "/" + _data.memberLimit;
         this._zongHeLabel.text = _data.levelSum;
         this._zhuQiLabel.text = _data.flagLevel + CN.COMMON_JI + "  " + _data.flagName;
         this._killBossLabel.text = _data.bossSum + "";
      }
   }
}

