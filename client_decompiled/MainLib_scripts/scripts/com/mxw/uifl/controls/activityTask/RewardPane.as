package com.mxw.uifl.controls.activityTask
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.filters.*;
   import flash.text.TextFormatAlign;
   
   public class RewardPane extends Sprite
   {
      
      private var rewardTxt:MLabel;
      
      private var hLine:LineHPicF;
      
      private var itemIcon1:ItemWindowCell;
      
      private var checkedImg:MovieClip;
      
      private var itemIcon:ItemWindowCell;
      
      private var background:Sprite;
      
      private var rewardTxt1:MLabel;
      
      private var titleTxt:MLabel;
      
      public function RewardPane()
      {
         super();
         this.initView();
      }
      
      public function setEnabled(param1:Boolean) : void
      {
         if(!param1)
         {
            this.checkedImg.visible = true;
            this.titleTxt.alpha = this.hLine.alpha = this.rewardTxt.alpha = this.rewardTxt1.alpha = this.itemIcon.alpha = this.itemIcon1.alpha = 0.6;
            this.checkedImg.filters = [new ColorMatrixFilter([1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0])];
         }
         else
         {
            this.checkedImg.visible = false;
            this.checkedImg.filters = null;
            this.titleTxt.alpha = this.hLine.alpha = this.rewardTxt.alpha = this.rewardTxt1.alpha = this.itemIcon.alpha = this.itemIcon1.alpha = 1;
         }
      }
      
      private function initView() : void
      {
         this.background = new MPane_background();
         this.background.width = 150;
         this.background.height = 98;
         addChild(this.background);
         this.titleTxt = new MLabel();
         this.titleTxt.fontSize = 12;
         this.titleTxt.bold = true;
         this.titleTxt.color = UIConfig.UI_YELLOW;
         this.titleTxt.align = TextFormatAlign.CENTER;
         this.titleTxt.width = this.background.width - 2 * UIConfig.CONTENT_GAP;
         this.titleTxt.x = UIConfig.CONTENT_GAP;
         this.titleTxt.y = 3;
         this.titleTxt.adjustContent = false;
         this.background.addChild(this.titleTxt);
         this.hLine = new LineHPicF();
         this.hLine.width = this.background.width - 10;
         this.hLine.x = 5;
         this.hLine.y = 23;
         this.background.addChild(this.hLine);
         this.rewardTxt = BaseUtil.getLabel("",16777215,true);
         this.rewardTxt.align = TextFormatAlign.LEFT;
         this.rewardTxt.x = 5;
         this.rewardTxt.y = 26;
         this.rewardTxt.width = 80;
         this.rewardTxt.height = 20;
         this.rewardTxt.adjustContent = false;
         this.background.addChild(this.rewardTxt);
         this.rewardTxt1 = BaseUtil.getLabel("",16777215,true);
         this.rewardTxt1.align = TextFormatAlign.LEFT;
         this.rewardTxt1.x = 90;
         this.rewardTxt1.y = this.rewardTxt.y;
         this.rewardTxt1.width = 55;
         this.rewardTxt1.height = this.rewardTxt.height;
         this.rewardTxt1.adjustContent = false;
         this.background.addChild(this.rewardTxt1);
         this.itemIcon = new ItemWindowCell();
         this.itemIcon.x = 20;
         this.itemIcon.y = this.rewardTxt.y + this.rewardTxt.height + UIConfig.TEXT_GAP;
         this.background.addChild(this.itemIcon);
         this.itemIcon1 = new ItemWindowCell();
         this.itemIcon1.x = this.background.width - this.itemIcon1.width - 20;
         this.itemIcon1.y = this.itemIcon.y;
         this.background.addChild(this.itemIcon1);
         this.checkedImg = new UISwfMovieClipAgent("UISwf_CheckIn_CheckedImg",true).mcIgnoreLoading;
         this.background.addChild(this.checkedImg);
         this.checkedImg.x = 45;
         this.checkedImg.y = this.itemIcon.y - UIConfig.CONTENT_GAP;
         this.checkedImg.rotation = -15;
         this.checkedImg.visible = false;
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:ItemData = null;
         var _loc5_:ItemData = null;
         if(param1.hasOwnProperty("reqScore"))
         {
            ActivityTaskManager.getInstance().levelArr.push(param1.reqScore);
            this.titleTxt.text = CN.replaceString(CN.REWARD_TITLE,param1.reqScore.toString());
         }
         if(param1.hasOwnProperty("exp"))
         {
            _loc2_ = int(API.dataCenter.stats.level);
            _loc3_ = param1.exp * Math.pow(_loc2_,3) / 100;
            this.rewardTxt.text = CN.EXP_INFO + _loc3_.toString();
         }
         if(param1.hasOwnProperty("dianjuan"))
         {
            this.rewardTxt1.text = CN.DIANJUAN_INFO + param1.dianjuan.toString();
         }
         if(param1.hasOwnProperty("itemId1") && param1.hasOwnProperty("cnt1"))
         {
            _loc4_ = ItemFactory.createSingleItem(param1.itemId1);
            _loc4_.canTrade = false;
            this.itemIcon.setCellValue(_loc4_);
            this.itemIcon.setDataCount_ItemWindow(param1.cnt1);
         }
         if(param1.hasOwnProperty("itemId2") && param1.hasOwnProperty("cnt2"))
         {
            _loc5_ = ItemFactory.createSingleItem(param1.itemId2);
            _loc5_.canTrade = false;
            this.itemIcon1.setCellValue(_loc5_);
            this.itemIcon1.setDataCount_ItemWindow(param1.cnt2);
         }
      }
   }
}

